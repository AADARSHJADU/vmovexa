import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart' as cm;
import 'package:vmovexa/app/theme/app_colors.dart';
import '../../../utils/finance_l10n.dart';
import '../../model/campaign_payment_model.dart';
import '../controller/campaign_payment_details_controller.dart';

class CampaignPaymentDetailsView extends GetView<CampaignPaymentDetailsController> {
  const CampaignPaymentDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildAppBar(context),

            // Content
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primaryButtonBlue),
                  );
                }

                final camp = controller.campaign.value;
                if (camp == null) {
                  return _buildNotFoundState();
                }

                return RefreshIndicator(
                  color: AppColors.primaryButtonBlue,
                  backgroundColor: const Color(0xFF1E293B),
                  onRefresh: controller.refreshDetails,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    children: [
                      // Header Card with Title, Statuses & Actions
                      _buildHeaderCard(camp),
                      const SizedBox(height: 16),

                      // 4 Top Key Metrics
                      _buildKeyMetrics(camp),
                      const SizedBox(height: 16),

                      // Section 1: Customer & Client Profile
                      _buildCustomerProfileSection(camp),
                      const SizedBox(height: 16),

                      // Section 2: Billing & Settlement Breakdown
                      _buildBillingSettlementSection(camp),
                      const SizedBox(height: 16),

                      // Section 3: Independent Screen Advertisements (Admin Panel Parity)
                      if (camp.advertisementConfigurations.isNotEmpty) ...[
                        _buildIndependentAdsSection(context, camp),
                        const SizedBox(height: 16),
                      ],

                      // Unlinked media or legacy creative assets (Admin Panel FinanceCampaignDetailsPage parity)
                      if (camp.unlinkedMedia.isNotEmpty || camp.advertisementConfigurations.isEmpty) ...[
                        _buildUnlinkedCreativeAssetsSection(context, camp),
                        const SizedBox(height: 16),
                      ],

                      // Section 4: Broadcast Flight Window (legacy campaigns without ad configs)
                      if (camp.advertisementConfigurations.isEmpty) ...[
                        _buildFlightWindowSection(camp),
                        const SizedBox(height: 16),
                      ],
                      const SizedBox(height: 12),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        border: Border(bottom: BorderSide(color: Color(0xFF334155), width: 1)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22),
            splashRadius: 22,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Obx(() {
              final c = controller.campaign.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    c != null ? c.code : 'campaign_payment_details'.tr,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    c != null ? c.title : 'campaign_payment_details'.tr,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            }),
          ),
          IconButton(
            onPressed: controller.refreshDetails,
            icon: const Icon(Icons.refresh, color: Colors.white, size: 20),
            splashRadius: 22,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            tooltip: 'refresh'.tr,
          ),
        ],
      ),
    );
  }

  Widget _buildNotFoundState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Color(0xFF94A3B8)),
            const SizedBox(height: 16),
            Text(
              'campaign_not_found'.tr,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back, size: 16),
              label: Text('back_to_campaign_payments'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(CampaignPaymentModel camp) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title & Statuses
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                camp.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildStatusBadge(camp.status),
              _buildPaymentPill(camp.isPaid),
            ],
          ),
          const SizedBox(height: 6),

          // Code & Brand Name
          Text(
            camp.code,
            style: const TextStyle(
              fontFamily: 'monospace',
              color: Color(0xFFCBD5E1),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (camp.brandName.isNotEmpty) ...[
            Text(
              camp.brandName,
              style: const TextStyle(
                color: Color(0xFF818CF8),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          if (!camp.isPaid) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.openShareModal,
                    icon: const Icon(Icons.share_outlined, size: 14, color: Colors.white),
                    label: Text(
                      'share_payment_link'.tr,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.openRecordPaymentModal,
                    icon: const Icon(Icons.check_circle_outline, size: 14, color: Colors.white),
                    label: Text(
                      'record_payment'.tr,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKeyMetrics(CampaignPaymentModel camp) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: 'campaign_status'.tr,
                value: CampaignPaymentModel.localizedStatusLabel(camp.status).toUpperCase(),
                subtitle: camp.scheduleStatus != null
                    ? '${'schedule'.tr}: ${camp.scheduleStatus}'
                    : null,
                icon: Icons.info_outline,
                color: camp.isLive ? const Color(0xFF10B981) : const Color(0xFF60A5FA),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                title: 'total_payable'.tr,
                value: camp.detailTotalPayable != null
                    ? '₹${camp.detailTotalPayable!.toStringAsFixed(0)}'
                    : 'not_recorded'.tr,
                subtitle: camp.isPaid ? 'status_paid'.tr : 'pending'.tr,
                icon: Icons.payments_outlined,
                color: const Color(0xFF10B981),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: 'flight_duration'.tr,
                value: '${camp.durationDays} ${'days'.tr}',
                subtitle: camp.startDate != null
                    ? FinanceL10n.formatDate(camp.startDate!, padDay: false)
                    : null,
                icon: Icons.flight_takeoff_outlined,
                color: const Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricTile(
                title: 'slot_playtime'.tr,
                value: '${camp.durationPerPlaySec}${'fin_sec_short'.tr} ${'per_play'.tr}',
                subtitle: FinanceL10n.displaySlotType(camp.slotType),
                icon: Icons.play_circle_outline,
                color: const Color(0xFFA855F7),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    String? subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Icon(icon, size: 14, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  // ----------------- Section 1: Customer & Client Profile -----------------
  Widget _buildCustomerProfileSection(CampaignPaymentModel camp) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF4F46E5).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.business_outlined, size: 16, color: Color(0xFF818CF8)),
              ),
              const SizedBox(width: 8),
              Text(
                'customer_client_profile'.tr.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Client & Company Grid
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildDetailBox(
                  label: 'client_company'.tr,
                  value: camp.clientName.isNotEmpty ? camp.clientName : '—',
                  subValue: camp.clientCompany.isNotEmpty ? camp.clientCompany : null,
                  subColor: const Color(0xFF818CF8),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDetailBox(
                  label: 'contact_details'.tr,
                  value: camp.clientPhone.isNotEmpty ? camp.clientPhone : '—',
                  icon: camp.clientPhone.isNotEmpty ? Icons.phone : null,
                  subValue: camp.clientEmail.isNotEmpty ? camp.clientEmail : null,
                  subIcon: camp.clientEmail.isNotEmpty ? Icons.email_outlined : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildDetailBox(
                  label: 'location'.tr,
                  value: [camp.clientCity, camp.clientState].where((s) => s.isNotEmpty).join(', ').isNotEmpty
                      ? [camp.clientCity, camp.clientState].where((s) => s.isNotEmpty).join(', ')
                      : '—',
                  subValue: camp.clientAddress.isNotEmpty ? camp.clientAddress : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDetailBox(
                  label: 'registered_agency'.tr,
                  value: camp.advertiserCompanyName.isNotEmpty ? camp.advertiserCompanyName : '—',
                  subValue: camp.advertiserEmail.isNotEmpty ? camp.advertiserEmail : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------- Section 2: Billing & Settlement Breakdown -----------------
  Widget _buildBillingSettlementSection(CampaignPaymentModel camp) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.receipt_long_outlined, size: 16, color: Color(0xFF10B981)),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'billing_settlement_breakdown'.tr.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 5),
                      _buildSettlementStatusPill(camp.isPaid),
                    ],
                  ),
                ],
              ),

            ],
          ),

          const SizedBox(height: 14),

          if (!camp.savedBreakdown.available && !camp.hasSavedDetailTotal)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF78350F).withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD97706).withValues(alpha: 0.6)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'payment_breakdown_not_recorded'.tr,
                    style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'payment_breakdown_not_recorded_sub'.tr,
                    style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 11),
                  ),
                ],
              ),
            )
          else ...[
            if (camp.savedBreakdown.items.isNotEmpty) ...[
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'saved_breakdown_item'.tr.toUpperCase(),
                            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'amount_label'.tr.toUpperCase(),
                            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: Color(0xFF1E293B), height: 1),
                    ...camp.savedBreakdown.items.map((item) {
                      final isDisc = item.isDiscount;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.label,
                                style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 11.5, fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${isDisc ? '- ' : ''}₹${item.amount.abs().toStringAsFixed(2)}',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                color: isDisc ? const Color(0xFF34D399) : Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                if (camp.detailTaxableAmount != null) ...[
                  Expanded(
                    child: _buildDetailBox(
                      label: 'saved_taxable_amount'.tr,
                      value: '₹${camp.detailTaxableAmount!.toStringAsFixed(2)}',
                      isBoldLarge: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                if (camp.detailTaxAmount != null)
                  Expanded(
                    child: _buildDetailBox(
                      label: 'saved_tax_amount'.tr,
                      value: '₹${camp.detailTaxAmount!.toStringAsFixed(2)}',
                      isBoldLarge: true,
                    ),
                  ),
              ],
            ),
            if (camp.detailTaxableAmount != null || camp.detailTaxAmount != null) const SizedBox(height: 10),
            Row(
              children: [
                if (camp.detailTotalPayable != null) ...[
                  Expanded(
                    child: _buildDetailBox(
                      label: 'saved_total_payable'.tr,
                      value: '₹${camp.detailTotalPayable!.toStringAsFixed(2)}',
                      isBoldLarge: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: _buildDetailBox(
                    label: 'payment_method'.tr,
                    value: camp.paymentMethod != null
                        ? FinanceL10n.displayPaymentMethod(camp.paymentMethod!)
                        : (camp.isPaid ? 'settled'.tr : 'unpaid'.tr),
                    subValue: camp.paidAt != null
                        ? '${'paid'.tr}: ${FinanceL10n.formatDateTime(camp.paidAt!, padDay: false, padHour: false)}'
                        : null,
                  ),
                ),
              ],
            ),
          ],

          // Reference Fields
          if (camp.paymentCode.isNotEmpty || camp.gatewayRef.isNotEmpty || camp.collectorName.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Column(
                children: [
                  if (camp.paymentCode.isNotEmpty)
                    _buildReferenceRow('payment_ledger_code'.tr, camp.paymentCode),
                  if (camp.gatewayRef.isNotEmpty) ...[
                    if (camp.paymentCode.isNotEmpty) const SizedBox(height: 8),
                    _buildReferenceRow('utr_transaction_ref'.tr, camp.gatewayRef),
                  ],
                  if (camp.collectorName.isNotEmpty) ...[
                    if (camp.gatewayRef.isNotEmpty || camp.paymentCode.isNotEmpty)
                      const SizedBox(height: 8),
                    _buildReferenceRow('recorded_by'.tr, camp.collectorName, isMono: false),
                  ],
                ],
              ),
            ),
          ],

          // Checkout Link Box (if unpaid)
          if (!camp.isPaid && controller.checkoutUrl.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'direct_checkout_link'.tr,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFF334155)),
                          ),
                          child: Text(
                            controller.checkoutUrl,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              color: Color(0xFFCBD5E1),
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: controller.copyCheckoutUrl,
                        icon: const Icon(Icons.copy, size: 12,color: Colors.white),
                        label: Text('copy'.tr, style: const TextStyle(fontSize: 11,color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ----------------- Section 3: Broadcast Flight Window -----------------
  Widget _buildFlightWindowSection(CampaignPaymentModel camp) {
    final startStr = camp.startDate != null ? FinanceL10n.formatDate(camp.startDate!, padDay: false) : '—';
    final endStr = camp.endDate != null ? FinanceL10n.formatDate(camp.endDate!, padDay: false) : '—';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.access_time_outlined, size: 16, color: Color(0xFF38BDF8)),
              ),
              const SizedBox(width: 8),
              Text(
                'broadcast_flight_window'.tr.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _buildDetailBox(
                  label: 'flight_dates'.tr,
                  value: '$startStr ${'to'.tr} $endStr',
                  subValue: '${'total'.tr}: ${camp.durationDays} ${'days'.tr}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDetailBox(
                  label: 'daily_window'.tr,
                  value: '${FinanceL10n.formatTimeString(camp.broadcastStartTime)} – ${FinanceL10n.formatTimeString(camp.broadcastEndTime)}',
                  subValue: '${'loop'.tr}: ${camp.frequency}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          _buildDetailBox(
            label: 'active_days'.tr,
            value: camp.activeDaysFormatted,
            subValue: '${'slot_type'.tr}: ${FinanceL10n.displaySlotType(camp.slotType)} • ${camp.durationPerPlaySec}${'fin_sec_short'.tr} ${'duration'.tr}',
          ),
        ],
      ),
    );
  }

  Widget _buildUnlinkedCreativeAssetsSection(BuildContext context, CampaignPaymentModel camp) {
    final assets = camp.unlinkedMedia;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFA855F7).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.perm_media_outlined, size: 16, color: Color(0xFFC084FC)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'creative_media_assets_title'.tr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFA855F7).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.3)),
                ),
                child: Text(
                  '${assets.length} ${'attached_assets_suffix'.tr}',
                  style: const TextStyle(color: Color(0xFFC084FC), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (assets.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              alignment: Alignment.center,
              child: Text(
                'no_creative_assets_msg'.tr,
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
              ),
            )
          else
            Column(
              children: assets.asMap().entries.map((entry) {
                final idx = entry.key + 1;
                final asset = entry.value;
                final isVideo = controller.isVideoAsset(asset);
                final rawUrl = asset.fileUrl.trim();
                final resolvedUrl = controller.resolveMediaUrl(rawUrl);
                final isPdf = asset.mediaType == 'pdf' || rawUrl.toLowerCase().endsWith('.pdf');
                final ytId = controller.extractYouTubeId(rawUrl);
                final fileName = rawUrl.split('/').where((s) => s.isNotEmpty).isNotEmpty
                    ? rawUrl.split('/').where((s) => s.isNotEmpty).last.split('?').first
                    : 'fin_asset_numbered'.trParams({'idx': '$idx'});

                return Container(
                  margin: EdgeInsets.only(bottom: idx == assets.length ? 0 : 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$idx. $fileName',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6366F1).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.45)),
                            ),
                            child: Text(
                              FinanceL10n.displayMediaType(asset.mediaType).toUpperCase(),
                              style: const TextStyle(color: Color(0xFFA5B4FC), fontSize: 9.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${asset.resolution} · ${asset.durationSec}${'fin_sec_short'.tr}',
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
                      ),
                      const SizedBox(height: 10),
                      if (!isVideo && !isPdf && ytId == null && asset.mediaType != 'url' && resolvedUrl.isNotEmpty)
                        GestureDetector(
                          onTap: () => _showImagePreviewDialog(context, resolvedUrl, fileName),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              resolvedUrl,
                              width: double.infinity,
                              height: 150,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => TextButton.icon(
                                onPressed: () => controller.openMediaInBrowser(rawUrl),
                                icon: const Icon(Icons.open_in_new_rounded, size: 14),
                                label: Text('open_media_btn'.tr, style: const TextStyle(fontSize: 11)),
                              ),
                            ),
                          ),
                        )
                      else if (isVideo)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF60A5FA), size: 18),
                            label: Text('play_open_video_btn'.tr, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                            onPressed: () => controller.openVideo(rawUrl),
                          ),
                        )
                      else if (isPdf)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFEF4444), size: 18),
                            label: Text('open_pdf_btn'.tr, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                            onPressed: () => controller.openMediaInBrowser(rawUrl),
                          ),
                        )
                      else
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.link_rounded, color: Color(0xFF38BDF8), size: 18),
                            label: Text(
                              ytId != null ? 'watch_on_youtube_btn'.tr : 'visit_link_btn'.tr,
                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () => controller.openMediaInBrowser(rawUrl),
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  // ----------------- Section 3: Independent Screen Advertisements -----------------
  Widget _buildIndependentAdsSection(BuildContext context, CampaignPaymentModel camp) {
    final ads = camp.advertisementConfigurations;
    if (ads.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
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
                      'independent_screen_ads_title'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'independent_screen_ads_sub'.tr,
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.4)),
                ),
                child: Text(
                  'ads_count_badge'.trParams({'count': '${ads.length}'}),
                  style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(ads.length, (index) {
            final ad = ads[index];
            return Obx(() {
              final isOpen = controller.expandedAdId.value == ad.id;
              final primaryMedia = ad.media.isNotEmpty ? ad.media.first : null;
              return Container(
                margin: EdgeInsets.only(bottom: index == ads.length - 1 ? 0 : 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isOpen ? const Color(0xFF3B82F6).withValues(alpha: 0.7) : const Color(0xFF334155),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => controller.toggleAdExpanded(ad.id),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2563EB),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 10),
                            _buildAdCreativeThumbnail(context, primaryMedia),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          ad.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      if (!ad.isEnabled) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEF4444).withValues(alpha: 0.16),
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.45)),
                                          ),
                                          child: Text(
                                            'status_disabled'.tr,
                                            style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 9, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ad.screensDisplayLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ad.scheduleSummaryText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              isOpen ? Icons.remove_rounded : Icons.add_rounded,
                              color: const Color(0xFFCBD5E1),
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isOpen)
                      Container(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(color: Color(0xFF1E293B), height: 16),
                            _buildAdMediaPlaylistBox(context, ad),
                            const SizedBox(height: 10),
                            _buildAdGeoLocationsBox(ad),
                            const SizedBox(height: 10),
                            _buildAdScheduleDeliveryBox(ad),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            });
          }),
        ],
      ),
    );
  }

  Widget _buildAdCreativeThumbnail(BuildContext context, cm.CampaignMediaAsset? asset) {
    if (asset == null || (asset.fileUrl ?? '').trim().isEmpty) {
      return Container(
        width: 72,
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        alignment: Alignment.center,
        child: Text('fin_no_media'.tr, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 9.5, fontWeight: FontWeight.bold)),
      );
    }

    final rawUrl = asset.fileUrl!.trim();
    final resolvedUrl = ApiConstants.resolveFileUrl(rawUrl);
    final rawType = (asset.mediaType ?? '').toLowerCase();
    final lowerUrl = rawUrl.toLowerCase();
    final isVideo = rawType == 'video' || lowerUrl.endsWith('.mp4') || lowerUrl.endsWith('.mov') || lowerUrl.endsWith('.webm');
    final isPdf = rawType == 'pdf' || lowerUrl.endsWith('.pdf');
    final ytId = controller.extractYouTubeId(rawUrl);

    if (ytId != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          'https://img.youtube.com/vi/$ytId/hqdefault.jpg',
          width: 72,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _mediaFallbackIcon(Icons.play_circle_fill_rounded, 'YT'),
        ),
      );
    }
    if (isVideo) {
      return _mediaFallbackIcon(Icons.play_circle_fill_rounded, 'fin_media_video'.tr);
    }
    if (isPdf) {
      return _mediaFallbackIcon(Icons.picture_as_pdf_rounded, 'finance_help.pdf_badge'.tr);
    }
    return GestureDetector(
      onTap: () => _showImagePreviewDialog(context, resolvedUrl, asset.displayName),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          resolvedUrl,
          width: 72,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _mediaFallbackIcon(Icons.broken_image_outlined, 'fin_media_img'.tr),
        ),
      ),
    );
  }

  Widget _mediaFallbackIcon(IconData icon, String label) {
    return Container(
      width: 72,
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFF60A5FA), size: 20),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 8.5, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAdMediaPlaylistBox(BuildContext context, cm.CampaignAdConfigModel ad) {
    final items = ad.media;
    return Obx(() {
      final showPlaylist = controller.expandedPlaylistAdIds.contains(ad.id);
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => controller.toggleAdPlaylist(ad.id),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'media_playlist_count'.trParams({'count': '${items.length}'}),
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Icon(
                      showPlaylist ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: const Color(0xFFCBD5E1),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            if (showPlaylist)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: items.isEmpty
                    ? Text('no_media_attached'.tr, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11))
                    : Column(
                        children: items.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final asset = entry.value;
                          final rawUrl = (asset.fileUrl ?? '').trim();
                          final resolved = ApiConstants.resolveFileUrl(rawUrl);
                          final mType = (asset.mediaType ?? 'image').toLowerCase();
                          final isVideo = mType == 'video' || rawUrl.toLowerCase().endsWith('.mp4');
                          final isPdf = mType == 'pdf' || rawUrl.toLowerCase().endsWith('.pdf');
                          final dur = asset.displayDurationSec ?? asset.durationSec ?? ad.displayDurationSec;
                          return Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF334155)),
                            ),
                            child: Row(
                              children: [
                                _buildAdCreativeThumbnail(context, asset),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${idx + 1}. ${asset.displayName}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${FinanceL10n.displayMediaType(mType)} / ${'seconds_count'.trParams({'sec': '$dur'})}${asset.fileSize != null ? ' / ${FinanceL10n.formatFileSize(asset.fileSize.toString())}' : ''}${asset.resolution != null ? ' / ${asset.resolution}' : ''}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ),
                                if (resolved.isNotEmpty)
                                  IconButton(
                                    icon: Icon(
                                      isVideo
                                          ? Icons.play_arrow_rounded
                                          : (isPdf ? Icons.open_in_new_rounded : Icons.fullscreen_rounded),
                                      color: const Color(0xFF60A5FA),
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      if (!isVideo && !isPdf && controller.extractYouTubeId(rawUrl) == null) {
                                        _showImagePreviewDialog(context, resolved, asset.displayName);
                                      } else {
                                        controller.openMediaInBrowser(resolved);
                                      }
                                    },
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildAdGeoLocationsBox(cm.CampaignAdConfigModel ad) {
    final zones = ad.geofences;
    final validZones = zones.where((z) => z.latitude != null && z.longitude != null).toList();
    return Obx(() {
      final showGeo = controller.expandedGeoAdIds.contains(ad.id);
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => controller.toggleAdGeo(ad.id),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'geo_locations_count'.trParams({'count': '${zones.length}'}),
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Icon(
                      showGeo ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: const Color(0xFFCBD5E1),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            if (showGeo)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: zones.isEmpty
                    ? Text(
                        'no_locations_selected'.tr,
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...zones.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final f = entry.value;
                            final label = f.label.trim().isNotEmpty
                                ? f.label.trim()
                                : 'location_n'.trParams({'n': '${idx + 1}'});
                            final radiusKm = f.radiusKm.toStringAsFixed(1);
                            final latStr = f.latitude != null ? f.latitude!.toStringAsFixed(5) : '-';
                            final lngStr = f.longitude != null ? f.longitude!.toStringAsFixed(5) : '-';
                            return Container(
                              margin: const EdgeInsets.only(top: 6),
                              padding: const EdgeInsets.all(9),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFF334155)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${idx + 1}. $label',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                  if (f.address.trim().isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      f.address.trim(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 10),
                                    ),
                                  ],
                                  const SizedBox(height: 3),
                                  Text(
                                    'geo_coords_summary'.trParams({
                                      'radius': radiusKm,
                                      'lat': latStr,
                                      'lng': lngStr,
                                    }),
                                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 9.5),
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (validZones.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 170,
                              width: double.infinity,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: FlutterMap(
                                  options: MapOptions(
                                    initialCenter: LatLng(validZones.first.latitude!, validZones.first.longitude!),
                                    initialZoom: 11.5,
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName: 'com.vmovexa.app',
                                    ),
                                    CircleLayer(
                                      circles: validZones
                                          .map(
                                            (z) => CircleMarker(
                                              point: LatLng(z.latitude!, z.longitude!),
                                              radius: z.radiusM.toDouble(),
                                              useRadiusInMeter: true,
                                              color: const Color(0xFF2563EB).withValues(alpha: 0.16),
                                              borderColor: const Color(0xFF2563EB),
                                              borderStrokeWidth: 2,
                                            ),
                                          )
                                          .toList(),
                                    ),
                                    MarkerLayer(
                                      markers: validZones.asMap().entries.map((entry) {
                                        final i = entry.key;
                                        final z = entry.value;
                                        return Marker(
                                          point: LatLng(z.latitude!, z.longitude!),
                                          width: 26,
                                          height: 26,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: const Color(0xFF2563EB),
                                              border: Border.all(color: Colors.white, width: 1.5),
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              '${i + 1}',
                                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildAdScheduleDeliveryBox(cm.CampaignAdConfigModel ad) {
    return Obx(() {
      final showSchedule = controller.expandedScheduleAdIds.contains(ad.id);
      final scheduleText = ad.scheduleType == 'shift' ? ad.shiftDisplayLabel : 'exact_slot_label'.tr;
      final runningTimeText = '${ad.startTime} – ${ad.endTime}${ad.endsNextDay ? ' (${'fin_next_day_short'.tr})' : ''}';
      final datesText = (ad.startDate.isNotEmpty || ad.endDate.isNotEmpty)
          ? '${ad.startDate.isNotEmpty ? ad.startDate : '-'} → ${ad.endDate.isNotEmpty ? ad.endDate : '-'}'
          : '-';
      final activeDaysText = ad.activeDays.isNotEmpty
          ? ad.activeDays.map(controller.getDayLabel).join(', ')
          : 'daily_all_days'.tr;
      final fallbackText = ad.fallbackBehavior == 'default'
          ? 'fallback_default_content'.tr
          : 'fallback_pause_ad'.tr;

      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => controller.toggleAdSchedule(ad.id),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'schedule_and_delivery'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Icon(
                      showSchedule ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: const Color(0xFFCBD5E1),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            if (showSchedule)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildScheduleFieldItem(
                            label: 'screen_label'.tr,
                            value: ad.screensDisplayLabel,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildScheduleFieldItem(
                            label: 'schedule_label'.tr,
                            value: scheduleText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildScheduleFieldItem(
                            label: 'running_time_label'.tr,
                            value: runningTimeText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildScheduleFieldItem(
                            label: 'dates_label'.tr,
                            value: datesText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildScheduleFieldItem(
                            label: 'active_days_label'.tr,
                            value: activeDaysText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildScheduleFieldItem(
                            label: 'display_duration_label'.tr,
                            value: 'seconds_count'.trParams({'sec': '${ad.displayDurationSec}'}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildScheduleFieldItem(
                            label: 'priority_label'.tr,
                            value: ad.priority,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildScheduleFieldItem(
                            label: 'rotation_weight_label'.tr,
                            value: '${ad.rotationWeight}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: _buildScheduleFieldItem(
                        label: 'outside_zone_gps_label'.tr,
                        value: fallbackText,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildScheduleFieldItem({
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 9.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _showImagePreviewDialog(BuildContext context, String imageUrl, String title) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 720),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF334155)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Dialog Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E293B),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  border: Border(bottom: BorderSide(color: Color(0xFF334155))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close, color: Color(0xFF94A3B8), size: 20),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              // Interactive Image Body with Pinch-To-Zoom & Pan
              Flexible(
                child: Container(
                  color: Colors.black,
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryButtonBlue,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.broken_image, size: 48, color: Color(0xFFEF4444)),
                              const SizedBox(height: 8),
                              Text(
                                'image_preview_failed'.tr,
                                style: const TextStyle(color: Color(0xFF94A3B8)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              // Dialog Footer with Controls
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E293B),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  border: Border(top: BorderSide(color: Color(0xFF334155))),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.pinch_outlined, size: 14, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 6),
                        Text(
                          'pinch_to_zoom'.tr,
                          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => controller.openMediaInBrowser(imageUrl),
                            icon: const Icon(Icons.open_in_new, size: 14, color: Color(0xFF818CF8)),
                            label: Text(
                              'open_in_browser'.tr,
                              style: const TextStyle(color: Color(0xFF818CF8), fontSize: 11),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF4F46E5)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => controller.copyCode(imageUrl, 'fin_image_url_label'.tr),
                            icon: const Icon(Icons.copy, size: 14, color: Color(0xFF10B981)),
                            label: Text(
                              'copy'.tr,
                              style: const TextStyle(color: Color(0xFF10B981), fontSize: 11),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF10B981)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
      ),
    );
  }

  // ----------------- Helpers -----------------
  Widget _buildDetailBox({
    required String label,
    required String value,
    String? subValue,
    Color? subColor,
    IconData? icon,
    IconData? subIcon,
    bool isBoldLarge = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF334155).withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 12, color: const Color(0xFF94A3B8)),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isBoldLarge ? 14 : 12,
                    fontWeight: isBoldLarge ? FontWeight.w800 : FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (subValue != null) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                if (subIcon != null) ...[
                  Icon(subIcon, size: 11, color: const Color(0xFF64748B)),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    subValue,
                    style: TextStyle(
                      color: subColor ?? const Color(0xFF64748B),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReferenceRow(String label, String value, {bool isMono = true}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
        ),
        SizedBox(width: 10,),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontFamily: isMono ? 'monospace' : null,
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color border;
    Color text;

    switch (status.toLowerCase()) {
      case 'live':
        bg = const Color(0xFF064E3B).withValues(alpha: 0.6);
        border = const Color(0xFF059669);
        text = const Color(0xFF34D399);
        break;
      case 'pending_approval':
        bg = const Color(0xFF78350F).withValues(alpha: 0.6);
        border = const Color(0xFFF59E0B);
        text = const Color(0xFFFCD34D);
        break;
      case 'approved':
        bg = const Color(0xFF1E3A8A).withValues(alpha: 0.6);
        border = const Color(0xFF2563EB);
        text = const Color(0xFF60A5FA);
        break;
      case 'completed':
        bg = const Color(0xFF334155).withValues(alpha: 0.6);
        border = const Color(0xFF475569);
        text = const Color(0xFFCBD5E1);
        break;
      case 'paused':
        bg = const Color(0xFF78350F).withValues(alpha: 0.6);
        border = const Color(0xFFD97706);
        text = const Color(0xFFFBBF24);
        break;
      case 'rejected':
        bg = const Color(0xFF7F1D1D).withValues(alpha: 0.6);
        border = const Color(0xFFDC2626);
        text = const Color(0xFFF87171);
        break;
      default:
        bg = const Color(0xFF1E293B);
        border = const Color(0xFF475569);
        text = const Color(0xFF94A3B8);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Text(
        CampaignPaymentModel.localizedStatusLabel(status).toUpperCase(),
        style: TextStyle(
          color: text,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildPaymentPill(bool isPaid) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isPaid
            ? const Color(0xFF064E3B).withValues(alpha: 0.45)
            : const Color(0xFF78350F).withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPaid ? const Color(0xFF059669) : const Color(0xFFD97706),
        ),
      ),
      child: Text(
        (isPaid ? 'paid'.tr : 'pending_payment'.tr).toUpperCase(),
        style: TextStyle(
          color: isPaid ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildSettlementStatusPill(bool isPaid) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isPaid
            ? const Color(0xFF064E3B).withValues(alpha: 0.35)
            : const Color(0xFF78350F).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPaid ? const Color(0xFF059669) : const Color(0xFFD97706),
        ),
      ),
      child: Text(
        isPaid ? 'settled'.tr : 'pending'.tr,
        style: TextStyle(
          color: isPaid ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
