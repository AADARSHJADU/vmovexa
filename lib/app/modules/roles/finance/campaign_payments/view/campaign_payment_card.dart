import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/finance_palette.dart';
import '../controller/campaign_payments_controller.dart';
import '../model/campaign_payment_model.dart';

class CampaignPaymentCard extends StatelessWidget {
  final CampaignPaymentModel campaign;
  final CampaignPaymentsController controller;

  const CampaignPaymentCard({
    super.key,
    required this.campaign,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: p.cardSlateBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: campaign.isLive
              ? p.green.withValues(alpha: 0.4)
              : p.slateBorder,
          width: campaign.isLive ? 1.5 : 1.0,
        ),
        boxShadow: p.cardShadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => controller.onCampaignTap(campaign),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Code Badge + Status Badge + Payment Pill
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Monospace Code Badge
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: p.inputBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: p.slateBorder),
                          ),
                          child: Text(
                            campaign.code,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              color: p.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        // Payment Pill (Paid / Pending)
                        _buildPaymentPill(p, campaign.isPaid),
                      ],
                    ),

                    // Status Badge (Live, Approved, Completed, Paused, Rejected)
                    _buildStatusBadge(p, campaign.status),
                  ],
                ),
                const SizedBox(height: 12),

                // Title & Brand Name
                Text(
                  campaign.title,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (campaign.brandName.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.sell_outlined,
                        size: 13,
                        color: p.indigoSoftText,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          campaign.brandName,
                          style: TextStyle(
                            color: p.indigoSoftText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),

                // Client Details Snippet
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.cardInnerBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: p.slateBorder.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: p.badgeNeutralBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.person_outline,
                          size: 14,
                          color: p.iconPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              campaign.clientDisplayName,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (campaign.clientPhone.isNotEmpty ||
                                campaign.clientEmail.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                campaign.clientPhone.isNotEmpty
                                    ? campaign.clientPhone
                                    : campaign.clientEmail,
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (campaign.durationDays > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: p.cardSlateBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: p.borderSubtle),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 11,
                                color: p.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${campaign.durationDays} ${'days'.tr}',
                                style: TextStyle(
                                  color: p.textBody,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Amount Breakdown Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'total_amount_inc_gst'.tr,
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '₹${campaign.totalPayable.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: p.green,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${'base'.tr}: ₹${campaign.budget.toStringAsFixed(0)} + ${'gst'.tr}: ₹${campaign.taxAmount.toStringAsFixed(0)}',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: p.textSubtle,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Divider
                Container(height: 1, color: p.slateBorder),
                const SizedBox(height: 12),

                // Bottom Action Buttons
                Row(
                  children: [
                    if (!campaign.isPaid) ...[
                      // Share Link Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => controller.openShareModal(campaign),
                          icon: Icon(
                            Icons.share_outlined,
                            size: 14,
                            color: p.indigoSoftText,
                          ),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'share_link'.tr,
                              maxLines: 1,
                              style: TextStyle(
                                color: p.indigoSoftText,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: p.indigo),
                            backgroundColor: p.indigo.withValues(alpha: 0.1),
                            padding: const EdgeInsets.symmetric(
                              vertical: 9,
                              horizontal: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Record Payment Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              controller.openRecordPaymentModal(campaign),
                          icon: Icon(
                            Icons.payments_outlined,
                            size: 14,
                            color: p.green,
                          ),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'record_payment'.tr,
                              maxLines: 1,
                              style: TextStyle(
                                color: p.green,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: p.green),
                            backgroundColor: p.green.withValues(alpha: 0.1),
                            padding: const EdgeInsets.symmetric(
                              vertical: 9,
                              horizontal: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],

                    // View Details Button with primaryGradient
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.gradientBlue.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => controller.onCampaignTap(campaign),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 9,
                                horizontal: 8,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'view_details'.tr,
                                        maxLines: 1,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.arrow_forward,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(FinPalette p, String status) {
    Color bg;
    Color border;
    Color text;
    final String label = CampaignPaymentModel.localizedStatusLabel(status).toUpperCase();
    bool isPulse = false;

    switch (status.toLowerCase()) {
      case 'live':
        bg = p.greenPillBg;
        border = p.green;
        text = p.greenText;
        isPulse = true;
        break;
      case 'pending_approval':
        bg = p.amberPillBg;
        border = p.amber;
        text = p.amberText;
        break;
      case 'approved':
        bg = p.bluePillBg;
        border = p.blue;
        text = p.blueText;
        break;
      case 'completed':
        bg = p.badgeNeutralBg;
        border = p.slateBorder;
        text = p.textBody;
        break;
      case 'paused':
        bg = p.amberPillBg;
        border = p.amber;
        text = p.amberText;
        break;
      case 'rejected':
        bg = p.redPillBg;
        border = p.red;
        text = p.redText;
        break;
      default:
        bg = p.badgeNeutralBg;
        border = p.slateBorder;
        text = p.textMuted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isPulse) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: text, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: text,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentPill(FinPalette p, bool isPaid) {
    if (isPaid) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: p.greenPillBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: p.green),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 11, color: p.greenText),
            const SizedBox(width: 4),
            Text(
              'paid'.tr.toUpperCase(),
              style: TextStyle(
                color: p.greenText,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: p.amberPillBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: p.amber),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.hourglass_empty,
              size: 11,
              color: p.amberText,
            ),
            const SizedBox(width: 4),
            Text(
              'pending'.tr.toUpperCase(),
              style: TextStyle(
                color: p.amberText,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }
  }
}
