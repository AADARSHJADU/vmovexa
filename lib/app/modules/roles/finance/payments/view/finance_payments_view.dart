import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/finance_l10n.dart';
import '../../utils/finance_palette.dart';
import '../controller/finance_payments_controller.dart';

class FinancePaymentsView extends GetView<FinancePaymentsController> {
  const FinancePaymentsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    if (!Get.isRegistered<FinancePaymentsController>()) {
      Get.put(FinancePaymentsController());
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: _buildHeader(p),
            ),
            Expanded(
              child: RefreshIndicator(
                color: p.violet,
                backgroundColor: p.cardAltBg,
                onRefresh: controller.onRefresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStatusTabs(p),
                            const SizedBox(height: 14),
                            _buildSearchAndFilterBar(context, p),
                            const SizedBox(height: 12),
                            _buildActiveFilterChips(p),
                          ],
                        ),
                      ),
                    ),
                    Obx(() {
                      if (controller.isLoading.value && controller.payments.isEmpty) {
                        return SliverFillRemaining(
                          child: Center(
                            child: CircularProgressIndicator(color: p.violet),
                          ),
                        );
                      }

                      if (controller.payments.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildEmptyState(p),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index < controller.payments.length) {
                                final item = controller.payments[index];
                                return _buildPaymentCard(context, p, item);
                              } else {
                                return _buildPaginationControls(p);
                              }
                            },
                            childCount: controller.payments.length + 1,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- HEADER ----------------
  Widget _buildHeader(FinPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'payment_settlements'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.raleway(
                  color: p.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Obx(
              () => IconButton(
                onPressed: controller.onRefresh,
                icon: controller.isRefreshing.value
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: p.iconSecondary,
                        ),
                      )
                    : Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 20),
                tooltip: 'refresh_settlements'.tr,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          'audit_inward_sub'.tr,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.raleway(
            color: p.textFaint,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ---------------- 4 STATUS TABS ----------------
  Widget _buildStatusTabs(FinPalette p) {
    return Obx(() {
      final currentTab = controller.selectedTab.value;
      final tabs = [
        {'id': 0, 'label': 'common_all'.tr, 'count': controller.allCount.value},
        {'id': 1, 'label': 'common_paid'.tr, 'count': controller.paidCount.value},
        {'id': 2, 'label': 'common_pending'.tr, 'count': controller.pendingCount.value},
        {'id': 3, 'label': 'common_failed'.tr, 'count': controller.failedCount.value},
        if (controller.refundedCount.value > 0 || currentTab == 4)
          {'id': 4, 'label': 'common_refunded'.tr, 'count': controller.refundedCount.value},
      ];

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: tabs.map((tab) {
            final int id = tab['id'] as int;
            final String label = tab['label'] as String;
            final int count = tab['count'] as int;
            final bool isSelected = currentTab == id;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => controller.switchTab(id),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : p.cardAltBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : p.border,
                      width: 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: p.indigo.withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : p.cardShadows,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : p.textLight70,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                      if (count > 0 || isSelected) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.25)
                                : p.badgeNeutralBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              color: isSelected ? Colors.white : p.textPrimary,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  // ---------------- SEARCH AND FILTER BAR ----------------
  Widget _buildSearchAndFilterBar(BuildContext context, FinPalette p) {
    return Row(
      children: [
        // Search Input
        Expanded(
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: p.cardAltBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.border),
              boxShadow: p.cardShadows,
            ),
            child: TextField(
              controller: controller.searchController,
              style: TextStyle(color: p.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'search_payments_hint'.tr,
                hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                prefixIcon: Icon(Icons.search_rounded, color: p.iconMuted, size: 18),
                suffixIcon: Obx(
                  () => controller.searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear_rounded, color: p.textFaint, size: 16),
                          onPressed: () {
                            controller.searchController.clear();
                          },
                        )
                      : const SizedBox.shrink(),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Filter Button
        Obx(() {
          final filterCount = controller.activeFilterCount;
          final bool hasActiveFilters = filterCount > 0;

          return InkWell(
            onTap: () => _openFilterBottomSheet(context, p),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                gradient: hasActiveFilters ? AppTheme.primaryGradient : null,
                color: hasActiveFilters ? null : p.cardAltBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasActiveFilters ? Colors.transparent : p.border,
                ),
                boxShadow: hasActiveFilters ? null : p.cardShadows,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.filter_list_rounded,
                    color: hasActiveFilters ? Colors.white : p.iconSecondary,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'filter_label'.tr,
                    style: TextStyle(
                      color: hasActiveFilters ? Colors.white : p.textLight70,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (hasActiveFilters) ...[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$filterCount',
                        style: TextStyle(
                          color: p.indigo,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ---------------- ACTIVE FILTER CHIPS ----------------
  Widget _buildActiveFilterChips(FinPalette p) {
    return Obx(() {
      final chips = <Widget>[];

      if (controller.selectedPayerType.value.isNotEmpty) {
        chips.add(_buildFilterChip(
          p,
          '${'filter_payer_type'.tr}: ${formatPayerLabel(controller.selectedPayerType.value)}',
          () => controller.applyFilters(payerType: ''),
        ));
      }
      if (controller.selectedPurpose.value.isNotEmpty) {
        chips.add(_buildFilterChip(
          p,
          '${'filter_purpose'.tr}: ${formatPurposeLabel(controller.selectedPurpose.value)}',
          () => controller.applyFilters(purpose: ''),
        ));
      }
      if (controller.selectedMethod.value.isNotEmpty) {
        chips.add(_buildFilterChip(
          p,
          '${'filter_method'.tr}: ${formatMethodLabel(controller.selectedMethod.value)}',
          () => controller.applyFilters(method: ''),
        ));
      }
      if (controller.selectedPaymentMode.value.isNotEmpty) {
        chips.add(_buildFilterChip(
          p,
          '${'filter_channel'.tr}: ${formatChannelLabel(controller.selectedPaymentMode.value)}',
          () => controller.applyFilters(paymentMode: ''),
        ));
      }
      if (controller.startDate.value.isNotEmpty || controller.endDate.value.isNotEmpty) {
        final startStr = controller.startDate.value.isNotEmpty ? controller.startDate.value : '';
        final endStr = controller.endDate.value.isNotEmpty ? controller.endDate.value : '';
        chips.add(_buildFilterChip(
          p,
          '$startStr - $endStr',
          () => controller.applyFilters(fromDate: '', toDate: ''),
        ));
      }
      if (controller.minAmount.value.isNotEmpty || controller.maxAmount.value.isNotEmpty) {
        final minStr = controller.minAmount.value.isNotEmpty ? '₹${controller.minAmount.value}' : '₹0';
        final maxStr = controller.maxAmount.value.isNotEmpty ? '₹${controller.maxAmount.value}' : 'any_amount'.tr;
        chips.add(_buildFilterChip(
          p,
          '$minStr - $maxStr',
          () => controller.applyFilters(minAmt: '', maxAmt: ''),
        ));
      }

      if (chips.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              ...chips,
              TextButton(
                onPressed: controller.resetFilters,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'clear_all'.tr,
                  style: TextStyle(
                    color: p.redText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildFilterChip(FinPalette p, String text, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: p.cardInnerBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(color: p.textLight70, fontSize: 11, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            child: Icon(Icons.close_rounded, color: p.textFaint, size: 13),
          ),
        ],
      ),
    );
  }

  // ---------------- PAYMENT CARD (MATCHING ADMIN PANEL) ----------------
  Widget _buildPaymentCard(BuildContext context, FinPalette p, Map<String, dynamic> pay) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    );

    // Resolve real persisted fields matching Admin Panel logic
    final id = (pay['id'] ?? '').toString();
    final code = (pay['code'] ?? pay['utr_number'] ?? pay['reference_number'] ?? pay['gateway_ref'] ?? id).toString();
    final rawStatus = (pay['status'] ?? '').toString().toLowerCase();

    // Client Name resolution matching PaymentsListPage.jsx
    final invoice = pay['invoice'] is Map ? Map<String, dynamic>.from(pay['invoice']) : null;
    final campaign = pay['campaign'] is Map ? Map<String, dynamic>.from(pay['campaign']) : null;
    final org = pay['organization'] is Map ? Map<String, dynamic>.from(pay['organization']) : null;

    final clientName = (invoice?['customer_name'] ??
            campaign?['client_name'] ??
            campaign?['client_company'] ??
            org?['name'] ??
            pay['customer_name'] ??
            pay['billing_name'] ??
            '—')
        .toString();

    final payerType = (pay['payer_type'] ?? '').toString().replaceAll('_', ' ');
    final purpose = (pay['purpose'] ?? '').toString().replaceAll('_', ' ');

    final amountNum = double.tryParse((pay['amount'] ?? invoice?['total'] ?? 0).toString().replaceAll(',', '')) ?? 0.0;
    final formattedAmount = currencyFormatter.format(amountNum);

    final paymentMode = (pay['payment_mode'] ?? '').toString().toLowerCase();
    final isOffline = paymentMode == 'offline';
    final rawMethod = isOffline ? (pay['offline_method'] ?? pay['method']) : (pay['method'] ?? pay['offline_method']);
    final methodLabel = rawMethod != null ? rawMethod.toString().replaceAll('_', ' ') : '—';

    // Dates
    final paidAtStr = pay['paid_at'] != null ? _formatDate(pay['paid_at'].toString()) : null;
    final createdAtStr = pay['created_at'] != null ? _formatDate(pay['created_at'].toString()) : '—';
    final settlementDate = paidAtStr ?? createdAtStr;

    // UTR / Reference
    final utrRef = (pay['utr_number'] ?? pay['reference_number'] ?? pay['gateway_ref'] ?? '').toString();

    // Status Styling
    final isPaid = rawStatus == 'success' || rawStatus == 'paid';
    final isPending = rawStatus == 'pending' || rawStatus == 'created';
    final isFailed = rawStatus == 'failed' || rawStatus == 'overdue';

    final Color statusColor = isPaid
        ? p.green
        : isPending
            ? p.amber
            : isFailed
                ? p.red
                : p.textSecondary;

    final Color statusBg = statusColor.withValues(alpha: 0.12);
    final Color statusBorder = statusColor.withValues(alpha: 0.3);
    final String statusLabel = isPaid
        ? 'common_paid'.tr
        : isPending
            ? 'common_pending'.tr
            : isFailed
                ? 'common_failed'.tr
                : rawStatus.toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header: Code + Status Badge + Mode Tag
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          code,
                          style: GoogleFonts.firaCode(
                            color: p.blueText,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (utrRef.isNotEmpty && utrRef != code) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: utrRef));
                            Get.snackbar(
                              'copied_label'.tr,
                              'utr_copied_success'.tr,
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: const Color(0xFF1E293B),
                              colorText: Colors.white,
                              duration: const Duration(seconds: 2),
                            );
                          },
                          child: Icon(
                            Icons.copy_rounded,
                            size: 13,
                            color: p.iconMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (paymentMode.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: isOffline ? p.amberPillBg : p.bluePillBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isOffline ? p.amber.withValues(alpha: 0.35) : p.blue.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      paymentMode.toUpperCase(),
                      style: TextStyle(
                        color: isOffline ? p.amberText : p.blueSoftText,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: p.border),

          // Card Body: Client Name, Meta Tags, Financial Row
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Client Name
                Text(
                  clientName,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                // Meta Line: Payer Type · Purpose
                if (payerType.isNotEmpty || purpose.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (payerType.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.badgeNeutralBg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            payerType.toUpperCase(),
                            style: TextStyle(
                              color: p.textFaint,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (payerType.isNotEmpty && purpose.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text('·', style: TextStyle(color: p.textSubtle)),
                        ),
                      if (purpose.isNotEmpty)
                        Flexible(
                          child: Text(
                            FinanceL10n.displayPaymentPurpose(purpose),
                            style: TextStyle(
                              color: p.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: 12),

                // Financial Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.cardInnerBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Amount
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'settlement_amount_caps'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textSubtle,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                formattedAmount,
                                style: GoogleFonts.firaCode(
                                  color: p.textPrimary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Method & Date
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              methodLabel.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.blueSoftText,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 10,
                                  color: p.iconMuted,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    settlementDate,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.textFaint,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Linked Invoice / Campaign Badge
                if (invoice?['code'] != null || campaign?['code'] != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.link_rounded,
                        size: 13,
                        color: p.iconMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'linked_ref'.tr,
                        style: TextStyle(color: p.textSubtle, fontSize: 10),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          (invoice?['code'] ?? campaign?['code']).toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.firaCode(
                            color: p.blueText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Action Button: View Details
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: SizedBox(
              width: double.infinity,
              height: 40,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ElevatedButton.icon(
                  onPressed: () => controller.navigateToDetails(pay),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.visibility_rounded, size: 15, color: Colors.white),
                  label: Flexible(
                    child: Text(
                      'view_details'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
          ),
        ],
      ),
    );
  }

  // ---------------- PAGINATION CONTROLS ----------------
  Widget _buildPaginationControls(FinPalette p) {
    return Obx(() {
      final current = controller.currentPage.value;
      final totalP = controller.totalPages.value;
      final totalI = controller.totalItems.value;

      if (totalI == 0) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.only(top: 8, bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: p.cardAltBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.border),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${'page_indicator'.tr} $current / $totalP ($totalI)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                IconButton(
                  onPressed: current > 1 ? () => controller.goToPage(current - 1) : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  color: p.iconSecondary,
                  disabledColor: p.textMuted.withValues(alpha: 0.4),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: current < totalP ? () => controller.goToPage(current + 1) : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                  color: p.iconSecondary,
                  disabledColor: p.textMuted.withValues(alpha: 0.4),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // ---------------- EMPTY STATE ----------------
  Widget _buildEmptyState(FinPalette p) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.cardInnerBg,
                shape: BoxShape.circle,
                border: Border.all(color: p.border),
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                size: 44,
                color: p.iconMuted,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'no_settlements'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'no_settlements_desc'.tr,
              style: TextStyle(
                color: p.textFaint,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            if (controller.activeFilterCount > 0 || controller.searchQuery.value.isNotEmpty) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: controller.resetFilters,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: p.indigo),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(Icons.refresh_rounded, size: 14, color: p.indigoText),
                label: Text(
                  'reset_filters'.tr,
                  style: TextStyle(color: p.indigoText, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------- ADVANCED FILTER BOTTOM SHEET ----------------
  void _openFilterBottomSheet(BuildContext context, FinPalette p) {
    final tempPayer = controller.selectedPayerType.value.obs;
    final tempPurpose = controller.selectedPurpose.value.obs;
    final tempMethod = controller.selectedMethod.value.obs;
    final tempMode = controller.selectedPaymentMode.value.obs;
    final tempStart = controller.startDate.value.obs;
    final tempEnd = controller.endDate.value.obs;
    final minCtrl = TextEditingController(text: controller.minAmount.value);
    final maxCtrl = TextEditingController(text: controller.maxAmount.value);

    List<Map<String, String>> buildDynamicOptions(
      List<String> apiValues,
      List<Map<String, String>> defaults,
      Map<String, String> labels,
    ) {
      if (apiValues.isEmpty) return defaults;
      final out = <Map<String, String>>[{'value': '', 'label': 'common_all'.tr}];
      for (final raw in apiValues) {
        final key = raw.trim();
        if (key.isEmpty) continue;
        final mapped = labels[key.toLowerCase()] ??
            key
                .split('_')
                .where((w) => w.isNotEmpty)
                .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
                .join(' ');
        out.add({'value': key, 'label': mapped});
      }
      return out;
    }

    final defaultPayerOptions = [
      {'value': '', 'label': 'common_all'.tr},
      {'value': 'tenant', 'label': 'payer_tenant_admin'.tr},
      {'value': 'government', 'label': 'payer_government'.tr},
    ];

    final defaultPurposeOptions = [
      {'value': '', 'label': 'common_all'.tr},
      {'value': 'saas_subscription', 'label': 'purpose_saas_subscription'.tr},
      {'value': 'psa_spend', 'label': 'purpose_psa_spend'.tr},
    ];

    final defaultMethodOptions = [
      {'value': '', 'label': 'common_all'.tr},
      {'value': 'razorpay', 'label': 'method_razorpay'.tr},
      {'value': 'bank_transfer', 'label': 'bank_transfer'.tr},
    ];

    final defaultChannelOptions = [
      {'value': '', 'label': 'common_all'.tr},
      {'value': 'online', 'label': 'channel_online'.tr},
      {'value': 'offline', 'label': 'channel_offline'.tr},
    ];

    final payerLabels = {
      'tenant': 'payer_tenant_admin'.tr,
      'advertiser': 'payer_advertiser'.tr,
      'government': 'payer_government'.tr,
      'platform': 'payer_platform'.tr,
    };
    final purposeLabels = {
      'saas_subscription': 'purpose_saas_subscription'.tr,
      'ad_spend': 'purpose_ad_spend'.tr,
      'psa_spend': 'purpose_psa_spend'.tr,
      'payout': 'purpose_payout'.tr,
      'wallet_topup': 'purpose_wallet_topup'.tr,
      'refund': 'purpose_refund'.tr,
    };
    final methodLabels = {
      'razorpay': 'Razorpay',
      'upi': 'UPI',
      'bank_transfer': 'bank_transfer'.tr,
    };
    final channelLabels = {
      'online': 'channel_online'.tr,
      'offline': 'channel_offline'.tr,
    };

    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: p.border, width: 1.5),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: p.dragHandle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Sheet Title & Reset
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'filter_settlements'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    tempPayer.value = '';
                    tempPurpose.value = '';
                    tempMethod.value = '';
                    tempMode.value = '';
                    tempStart.value = '';
                    tempEnd.value = '';
                    minCtrl.clear();
                    maxCtrl.clear();
                  },
                  child: Text(
                    'reset_filters'.tr,
                    style: TextStyle(color: p.redText, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Scrollable Filter Inputs in exact Admin Panel Order
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Payer Type (FilterSelect 1)
                    Obx(
                      () => _buildFilterSelectField(
                        context: context,
                        p: p,
                        label: 'filter_payer_type'.tr,
                        currentValue: tempPayer.value,
                        options: buildDynamicOptions(controller.payerTypeOptions, defaultPayerOptions, payerLabels),
                        onSelected: (val) => tempPayer.value = val,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 2. Purpose (FilterSelect 2)
                    Obx(
                      () => _buildFilterSelectField(
                        context: context,
                        p: p,
                        label: 'filter_purpose'.tr,
                        currentValue: tempPurpose.value,
                        options: buildDynamicOptions(controller.purposeOptions, defaultPurposeOptions, purposeLabels),
                        onSelected: (val) => tempPurpose.value = val,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 3. Payment Method (FilterSelect 3)
                    Obx(
                      () => _buildFilterSelectField(
                        context: context,
                        p: p,
                        label: 'filter_method'.tr,
                        currentValue: tempMethod.value,
                        options: buildDynamicOptions(controller.methodOptions, defaultMethodOptions, methodLabels),
                        onSelected: (val) => tempMethod.value = val,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4. Channel (FilterSelect 4)
                    Obx(
                      () => _buildFilterSelectField(
                        context: context,
                        p: p,
                        label: 'filter_channel'.tr,
                        currentValue: tempMode.value,
                        options: buildDynamicOptions(controller.paymentModeOptions, defaultChannelOptions, channelLabels),
                        onSelected: (val) => tempMode.value = val,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 5 & 6. From Date & To Date (FilterInput 5 & 6)
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionTitle(p, 'filter_from_date'.tr),
                              Obx(
                                () => _buildDatePickerField(
                                  context,
                                  p,
                                  'filter_from_date'.tr,
                                  tempStart.value,
                                  (selected) => tempStart.value = selected,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionTitle(p, 'filter_to_date'.tr),
                              Obx(
                                () => _buildDatePickerField(
                                  context,
                                  p,
                                  'filter_to_date'.tr,
                                  tempEnd.value,
                                  (selected) => tempEnd.value = selected,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 7 & 8. Minimum Amount & Maximum Amount (FilterInput 7 & 8)
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionTitle(p, 'filter_min_amount'.tr),
                              _buildTextField(p, minCtrl, '₹0'),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionTitle(p, 'filter_max_amount'.tr),
                              _buildTextField(p, maxCtrl, 'any_amount'.tr),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Apply Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Get.back();
                    controller.applyFilters(
                      payerType: tempPayer.value,
                      purpose: tempPurpose.value,
                      method: tempMethod.value,
                      paymentMode: tempMode.value,
                      fromDate: tempStart.value,
                      toDate: tempEnd.value,
                      minAmt: minCtrl.text.trim(),
                      maxAmt: maxCtrl.text.trim(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'apply_filters'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  // Helper formatting methods matching Admin Panel PaymentsListPage.jsx
  static String formatPayerLabel(String val) {
    final key = val.toLowerCase();
    if (key == 'tenant') return 'payer_tenant_admin'.tr;
    if (key == 'advertiser') return 'payer_advertiser'.tr;
    if (key == 'government') return 'payer_government'.tr;
    if (key == 'platform') return 'payer_platform'.tr;
    return val.isEmpty ? 'common_all'.tr : val;
  }

  static String formatPurposeLabel(String val) {
    final key = val.toLowerCase();
    if (key == 'saas_subscription') return 'purpose_saas_subscription'.tr;
    if (key == 'ad_spend') return 'purpose_ad_spend'.tr;
    if (key == 'psa_spend') return 'purpose_psa_spend'.tr;
    if (key == 'payout') return 'purpose_payout'.tr;
    if (key == 'wallet_topup') return 'purpose_wallet_topup'.tr;
    if (key == 'refund') return 'purpose_refund'.tr;
    return val.isEmpty ? 'common_all'.tr : val;
  }

  static String formatMethodLabel(String val) {
    if (val.isEmpty) return 'common_all'.tr;
    return FinanceL10n.displayPaymentMethod(val);
  }

  static String formatChannelLabel(String val) {
    final key = val.toLowerCase();
    if (key == 'online') return 'channel_online'.tr;
    if (key == 'offline') return 'channel_offline'.tr;
    return val.isEmpty ? 'common_all'.tr : val;
  }

  Widget _buildFilterSelectField({
    required BuildContext context,
    required FinPalette p,
    required String label,
    required String currentValue,
    required List<Map<String, String>> options,
    required Function(String) onSelected,
  }) {
    final selectedOption = options.firstWhere(
      (opt) => opt['value'] == currentValue,
      orElse: () => options.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(p, label),
        InkWell(
          onTap: () {
            _showOptionsSelectorDialog(
              context: context,
              p: p,
              title: label,
              currentValue: currentValue,
              options: options,
              onSelected: onSelected,
            );
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: currentValue.isNotEmpty ? p.indigo : p.border,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedOption['label'] ?? 'common_all'.tr,
                    style: TextStyle(
                      color: currentValue.isNotEmpty ? p.textPrimary : p.textLight70,
                      fontSize: 13,
                      fontWeight: currentValue.isNotEmpty ? FontWeight.w700 : FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: p.textFaint,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showOptionsSelectorDialog({
    required BuildContext context,
    required FinPalette p,
    required String title,
    required String currentValue,
    required List<Map<String, String>> options,
    required Function(String) onSelected,
  }) {
    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.65,
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: p.border, width: 1.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: p.dragHandle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                itemCount: options.length,
                separatorBuilder: (_, _) => Divider(height: 1, color: p.border),
                itemBuilder: (context, index) {
                  final opt = options[index];
                  final val = opt['value'] ?? '';
                  final lbl = opt['label'] ?? '';
                  final isSelected = val == currentValue;

                  return InkWell(
                    onTap: () {
                      Get.back();
                      onSelected(val);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              lbl,
                              style: TextStyle(
                                color: isSelected ? p.indigoText : p.textPrimary,
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: p.indigoText,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildSectionTitle(FinPalette p, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: p.textLight70,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildDatePickerField(
    BuildContext context,
    FinPalette p,
    String label,
    String currentValue,
    Function(String) onDateSelected,
  ) {
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: now,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          builder: (context, child) {
            return Theme(
              data: p.pickerTheme(context),
              child: child!,
            );
          },
        );
        if (picked != null) {
          final formatted = DateFormat('yyyy-MM-dd').format(picked);
          onDateSelected(formatted);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: p.inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              currentValue.isNotEmpty ? currentValue : label,
              style: TextStyle(
                color: currentValue.isNotEmpty ? p.textPrimary : p.textSubtle,
                fontSize: 11,
              ),
            ),
            Icon(Icons.calendar_today_rounded, size: 14, color: p.iconMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(FinPalette p, TextEditingController ctrl, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        style: TextStyle(color: p.textPrimary, fontSize: 12),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: p.textSubtle, fontSize: 11),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      return FinanceL10n.formatDate(dt);
    } catch (_) {
      return isoDate;
    }
  }
}
