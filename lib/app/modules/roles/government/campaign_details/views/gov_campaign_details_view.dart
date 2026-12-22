import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../../../../routes/app_routes.dart';
import '../controllers/gov_campaign_details_controller.dart';
import '../../dashboard/controllers/government_dashboard_controller.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/models/government_models.dart';

class GovCampaignDetailsView extends GetView<GovCampaignDetailsController> {
  const GovCampaignDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryButtonBlue),
            );
          }

          final c = controller.campaign.value;

          return Column(
            children: [
              // Top Bar Header
              _buildTopBar(context),

              // Scrollable Detail Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Header & Meta Summary (Breadcrumbs, Title, Badges, Action Buttons)
                      _buildTopHeader(c),

                      const SizedBox(height: 14),

                      // Conditional Banners (Payment pending sanction or Live broadcast)
                      if (c.isPaymentPending) ...[
                        _buildPaymentPendingBanner(c),
                        const SizedBox(height: 14),
                      ] else if (c.isLiveBroadcast) ...[
                        _buildLiveBroadcastingBanner(c),
                        const SizedBox(height: 14),
                      ],

                      // 5-Tab Horizontal Navigation Controller
                      _buildTabsController(c),

                      const SizedBox(height: 18),

                      // Active Tab Content
                      _buildActiveTabContent(c),

                      const SizedBox(height: 32),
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
  // TOP BAR HEADER
  // ==========================================
  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'gov_campaign_details.title'.tr,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 20),
            tooltip: 'common.refresh'.tr,
            onPressed: () {
              final cid = controller.campaign.value.id;
              if (cid != null && cid.isNotEmpty) {
                controller.fetchCampaignDetails(cid);
              }
            },
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TOP HEADER & META SUMMARY
  // ==========================================
  Widget _buildTopHeader(GovCampaignModel c) {
    final statusText = c.localizedStatus.toUpperCase();
    final statusColor = _getStatusColor(c.mappedStatus);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb: Government > Campaigns > CMP-...
          Row(
            children: [
              const Icon(Icons.account_balance_outlined, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  'gov_campaign_details.breadcrumb_gov'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              const Text('  /  ', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
              Flexible(
                child: Text(
                  'gov_campaign_details.breadcrumb_campaigns'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              const Text('  /  ', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
              Expanded(
                child: Text(
                  c.campaignCode,
                  style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Title + Badges
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 1),
                    ),
                    child: Text(
                      statusText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF334155), width: 1),
                    ),
                    child: Text(
                      c.campaignCode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Department / Ministry Subtitle
          Text.rich(
            TextSpan(
              text: '${'gov_campaign_details.dept_ministry'.tr} ',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5, fontWeight: FontWeight.w500),
              children: [
                TextSpan(
                  text: c.departmentOrClient,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                if (c.clientName != null && c.clientName!.isNotEmpty) ...[
                  TextSpan(text: ' · ${'gov_campaign_details.nodal_contact'.tr}: '),
                  TextSpan(
                    text: '${c.clientName} (${c.clientCompany ?? 'gov_campaign_details.dept_short'.tr})',
                    style: const TextStyle(color: Color(0xFFCBD5E1), fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action Buttons
          _buildActionButtons(c),
        ],
      ),
    );
  }

  // ==========================================
  // ACTION BUTTONS (Admin Panel Parity)
  // ==========================================
  Widget _buildActionButtons(GovCampaignModel c) {
    final rawStatus = (c.status ?? '').toLowerCase();
    final isDraft = rawStatus == 'draft';
    final isPending = rawStatus == 'pending_approval' || rawStatus == 'under review' || rawStatus == 'under_review';
    final isApproved = rawStatus == 'approved';
    final isLive = c.isLiveBroadcast;
    final isPaused = c.isPausedBroadcast;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        // Start Campaign (when approved)
        if (isApproved)
          InkWell(
            onTap: () => controller.handleStartCampaign(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow_rounded, size: 14, color: Colors.white),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'gov_campaign_details.start_campaign'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Submit for Review (when draft)
        if (isDraft)
          Obx(() {
            final submitting = controller.isSubmitting.value;
            return InkWell(
              onTap: submitting ? null : () => controller.handleSubmitCampaign(),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (submitting)
                      const SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    else
                      const Icon(Icons.send_rounded, size: 14, color: Colors.white),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'gov_campaign_details.submit_review'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

        // Pause Broadcast
        if (isLive)
          InkWell(
            onTap: () => controller.handlePauseCampaign(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.pause_rounded, size: 14, color: Colors.white),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'gov_campaign_details.pause_broadcast'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Resume Broadcast
        if (isPaused)
          InkWell(
            onTap: () => controller.handleStartCampaign(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow_rounded, size: 14, color: Colors.white),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'gov_campaign_details.resume_broadcast'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // End Ad
        if (isLive || isPaused)
          InkWell(
            onTap: () => controller.handleEndCampaign(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF334155),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.stop_rounded, size: 14, color: Colors.white70),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'gov_campaign_details.end_ad'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Edit
        if (isDraft || isPending || rawStatus == 'rejected')
          InkWell(
            onTap: (){
              Get.toNamed(
                Routes.GOVERNMENT_CREATE_CAMPAIGN,
                arguments: c,
              );
            },
            // onTap: () => Get.toNamed('/roles/government/create-campaign', arguments: c),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF475569)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.edit_outlined, size: 13, color: Colors.white70),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'common.edit'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Delete
        if (isDraft || isPending || rawStatus == 'rejected')
          InkWell(
            onTap: () => controller.handleDeleteCampaign(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.delete_outline_rounded, size: 13, color: Color(0xFFEF4444)),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'common.delete'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFFEF4444), fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ==========================================
  // STATUS BANNERS (Admin Panel Parity)
  // ==========================================
  Widget _buildPaymentPendingBanner(GovCampaignModel c) {
    final total = c.totalAmount > 0 ? c.totalAmount.round() : c.baseBudget.round();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF10B981), size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'gov_campaign_details.approved_compliance_banner'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${'gov_campaign_details.screen_slots_reserved_banner'.tr} ${c.totalScreens} ${'gov_campaign_details.awaiting_sanction_banner'.tr} ₹$total ${'gov_campaign_details.to_clear_broadcast'.tr}',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => controller.updateTab('payment_qr'),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.payments_outlined, size: 14, color: Colors.white),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'gov_campaign_details.record_treasury_sanction'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => controller.handleCopyCheckoutUrl(),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.share_outlined, size: 14, color: Colors.white),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 96),
                        child: Text(
                          'gov_campaign_details.share_link'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                      ),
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

  Widget _buildLiveBroadcastingBanner(GovCampaignModel c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFF10B981),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'gov_campaign_details.live_broadcasting_banner'.tr,
                  style: const TextStyle(color: Color(0xFFA7F3D0), fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  '${'gov_campaign_details.operating_slot'.tr} ${c.slotStartTime} – ${c.slotEndTime} ${'gov_campaign_details.ist'.tr} · ${c.totalScreens} ${'gov_campaign_details.active_screens'.tr}',
                  style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => controller.handlePauseCampaign(),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'gov_campaign_details.pause_ad'.tr,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 5-TAB HORIZONTAL SECTION CONTROLLER
  // ==========================================
  Widget _buildTabsController(GovCampaignModel c) {
    final total = c.totalAmount > 0 ? c.totalAmount.round() : c.baseBudget.round();
    final tabs = [
      {
        'id': 'all',
        'label': 'gov_campaign_details.all_details'.tr,
        'icon': Icons.info_outline_rounded,
        'count': null,
      },
      {
        'id': 'overview',
        'label': 'gov_campaign_details.overview_dept'.tr,
        'icon': Icons.business_outlined,
        'count': 'gov_campaign_details.dept_short'.tr,
      },
      {
        'id': 'media_fleet',
        'label': 'gov_campaign_details.creatives_fleet'.tr,
        'icon': Icons.video_library_outlined,
        'count': '${c.totalScreens} ${'gov_campaign_details.disp_short'.tr}',
      },
      {
        'id': 'schedule_budget',
        'label': 'gov_campaign_details.schedule_budget'.tr,
        'icon': Icons.calendar_today_outlined,
        'count': '₹$total',
      },
      {
        'id': 'payment_qr',
        'label': 'gov_campaign_details.clearance_qr'.tr,
        'icon': Icons.qr_code_2_rounded,
        'count': c.isPaymentSettled ? 'paid_status'.tr : 'sanction_status'.tr,
      },
    ];

    return Obx(() {
      final active = controller.selectedTab.value;

      return SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: tabs.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final tab = tabs[i];
            final tabId = tab['id'] as String;
            final isCurrent = active == tabId;
            final count = tab['count'] as String?;

            return InkWell(
              onTap: () => controller.updateTab(tabId),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: isCurrent ? AppTheme.primaryGradient : null,
                  color: isCurrent ? null : AppColors.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCurrent ? Colors.transparent : AppColors.cardBorder,
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab['icon'] as IconData,
                      size: 14,
                      color: isCurrent ? Colors.white : AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tab['label'] as String,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        color: isCurrent ? Colors.white : AppColors.textSecondary,
                        fontSize: 11.5,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    if (count != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: isCurrent ? Colors.white.withValues(alpha: 0.22) : const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          count,
                          style: TextStyle(
                            color: isCurrent ? Colors.white : const Color(0xFF94A3B8),
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  // ==========================================
  // DYNAMIC SECTION RENDERING
  // ==========================================
  Widget _buildActiveTabContent(GovCampaignModel c) {
    return Obx(() {
      final tab = controller.selectedTab.value;

      if (tab == 'all') {
        return Column(
          children: [
            _buildOverviewDeptSection(c),
            const SizedBox(height: 18),
            _buildMediaFleetSection(c),
            const SizedBox(height: 18),
            _buildScheduleBudgetSection(c),
            const SizedBox(height: 18),
            _buildClearanceQrSection(c),
          ],
        );
      } else if (tab == 'overview') {
        return Column(
          children: [
            _buildOverviewDeptSection(c),
            const SizedBox(height: 16),
            _buildFooterNav(prevTab: null, nextTab: 'media_fleet'),
          ],
        );
      } else if (tab == 'media_fleet') {
        return Column(
          children: [
            _buildMediaFleetSection(c),
            const SizedBox(height: 16),
            _buildFooterNav(prevTab: 'overview', nextTab: 'schedule_budget'),
          ],
        );
      } else if (tab == 'schedule_budget') {
        return Column(
          children: [
            _buildScheduleBudgetSection(c),
            const SizedBox(height: 16),
            _buildFooterNav(prevTab: 'media_fleet', nextTab: 'payment_qr'),
          ],
        );
      } else {
        return Column(
          children: [
            _buildClearanceQrSection(c),
            const SizedBox(height: 16),
            _buildFooterNav(prevTab: 'schedule_budget', nextTab: null),
          ],
        );
      }
    });
  }

  // ==========================================
  // SECTION 1: OVERVIEW & DEPARTMENT
  // ==========================================
  Widget _buildOverviewDeptSection(GovCampaignModel c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /*if (c.advertisementConfigurations.isNotEmpty) ...[
          _buildIndependentAdsSection(c),
          const SizedBox(height: 14),
        ],*/
        // 1A. Campaign Overview & Metadata
        Container(
          padding: const EdgeInsets.all(16),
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
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF6366F1)),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'gov_campaign_details.campaign_overview_meta'.tr.replaceAll('\n', ' ').toUpperCase(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 12,
                                fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Text(
                        'gov_campaign_details.step_1_info'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 9.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(color: AppColors.cardBorder, height: 24),
              _buildDataRow('gov_campaign_details.campaign_name'.tr, c.displayName),
              const SizedBox(height: 10),
              _buildDataRow('gov_campaign_details.dept_ministry'.tr, c.departmentOrClient),
              const SizedBox(height: 10),
              _buildDataRow('gov_campaign_details.campaign_type'.tr, c.localizedCampaignType),
              const SizedBox(height: 10),
              _buildDataRow('gov_campaign_details.strategic_objective'.tr, c.localizedStrategicObjective),
              const SizedBox(height: 10),
              _buildDataRow('gov_campaign_details.industry_category'.tr, c.localizedCategory),
              const SizedBox(height: 10),
              _buildDataRow('gov_campaign_details.submitted_on'.tr, c.submittedOnDisplay),
              const SizedBox(height: 10),
              _buildDataRow('gov_campaign_details.submitted_by'.tr, c.submittedByUser),
              const SizedBox(height: 10),
              _buildDataRow(
                'gov_campaign_details.screen_booking_mode'.tr,
                c.slotType == 'exclusive'
                    ? 'gov_campaign_details.exclusive_screen_position'.tr
                    : 'gov_campaign_details.shared_rotation'.tr,
              ),
              const SizedBox(height: 10),
              _buildDataRow(
                'gov_campaign_details.geo_zones'.tr,
                'gov_campaign_details.zones_count_parens'.trParams({'count': '${c.effectiveGeofences.length}'}),
              ),
              if (c.description != null && c.description!.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  '${'gov_campaign_details.brief_desc'.tr}:',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF334155), width: 1),
                  ),
                  child: Text(
                    c.description!,
                    style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11.5, height: 1.4),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 1B. Department / Authority Details
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.35), width: 1.2),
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
                        const Icon(Icons.account_balance_outlined, size: 16, color: Color(0xFF3B82F6)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'gov_campaign_details.dept_authority_details'.tr.replaceAll('\n', ' ').toUpperCase(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      'gov_campaign_details.payment_recipient'.tr,
                      style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const Divider(color: AppColors.cardBorder, height: 24),
              _buildDataRow('gov_campaign_details.contact_person'.tr, c.clientName ?? '–'),
              const SizedBox(height: 10),
              _buildDataRow('gov_campaign_details.dept_office_name'.tr, c.clientCompany ?? '–'),
              const SizedBox(height: 10),
              // Phone with call action
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      'gov_campaign_details.official_phone'.tr,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (c.clientPhone != null && c.clientPhone!.isNotEmpty) {
                          controller.handleOpenUrl('tel:${c.clientPhone}');
                        }
                      },
                      child: Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 13, color: Color(0xFF38BDF8)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              c.clientPhone ?? '–',
                              style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Email with mail action
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      'gov_campaign_details.official_email'.tr,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (c.clientEmail != null && c.clientEmail!.isNotEmpty) {
                          controller.handleOpenUrl('mailto:${c.clientEmail}');
                        }
                      },
                      child: Row(
                        children: [
                          const Icon(Icons.mail_outline_rounded, size: 13, color: Color(0xFF38BDF8)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              c.clientEmail ?? '–',
                              style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildDataRow(
                'gov_campaign_details.city_state'.tr,
                [c.clientCity, c.clientState].where((s) => s.isNotEmpty).join(', ') + (c.clientPincode.isNotEmpty ? ' (${c.clientPincode})' : ''),
              ),
              const SizedBox(height: 10),
              _buildDataRow('gov_campaign_details.office_hq_address'.tr, c.clientAddress.isNotEmpty ? c.clientAddress : '–'),
              if (c.clientLatitude != null && c.clientLongitude != null) ...[
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => controller.handleOpenUrl('https://www.google.com/maps/search/?api=1&query=${c.clientLatitude},${c.clientLongitude}'),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF38BDF8)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${'gov_campaign_details.view_map_pin'.tr} (${c.clientLatitude!.toStringAsFixed(4)}, ${c.clientLongitude!.toStringAsFixed(4)})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // SECTION 2: CREATIVES & FLEET
  // ==========================================
  Widget _buildMediaFleetSection(GovCampaignModel c) {
    final hasAdConfigs = c.advertisementConfigurations.isNotEmpty;
    final unlinkedMedia = c.unlinkedMediaList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasAdConfigs) ...[
          _buildIndependentAdsSection(c),
          const SizedBox(height: 14),
        ],
        if (unlinkedMedia.isNotEmpty || !hasAdConfigs) ...[
          _buildUnlinkedCreativeAssetsCard(unlinkedMedia),
          const SizedBox(height: 14),
        ],
        // 2B. Location & Geofencing Section (matching Admin Panel)
        if (!hasAdConfigs) ...[
        if (c.isGeofence)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header (matching Admin Panel: Location & Geofencing)
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.radar_rounded, color: Colors.white, size: 16),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'geofence_title'.tr,
                            style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'geofence_simple_help'.tr,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Interactive Map (FlutterMap with CircleLayer & MarkerLayer)
                Container(
                  height: 260,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Obx(() {
                    final fences = controller.displayGeofences;
                    final locs = controller.campaignLocations.value;
                    final vehicles = locs?.vehicles ?? const <TargetingVehicleModel>[];

                    final validFences = fences.where((f) => f.latitude != null && f.longitude != null).toList();
                    final centerLat = validFences.isNotEmpty ? validFences[0].latitude! : 22.7196;
                    final centerLng = validFences.isNotEmpty ? validFences[0].longitude! : 75.8577;

                    final circles = <CircleMarker>[];
                    final markers = <Marker>[];

                    for (int i = 0; i < validFences.length; i++) {
                      final f = validFences[i];
                      final latLng = LatLng(f.latitude!, f.longitude!);

                      circles.add(
                        CircleMarker(
                          point: latLng,
                          radius: f.radiusM.toDouble(),
                          useRadiusInMeter: true,
                          color: const Color(0xFF2563EB).withValues(alpha: 0.16),
                          borderColor: const Color(0xFF2563EB),
                          borderStrokeWidth: 2.2,
                        ),
                      );

                      markers.add(
                        Marker(
                          point: latLng,
                          width: 36,
                          height: 36,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppTheme.primaryGradient,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      );
                    }

                    // Add live bus markers if available
                    for (final v in vehicles) {
                      if (v.lat != null && v.lng != null) {
                        final isInside = v.state == 'inside';
                        markers.add(
                          Marker(
                            point: LatLng(v.lat!, v.lng!),
                            width: 14,
                            height: 14,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isInside ? const Color(0xFF10B981) : const Color(0xFF64748B),
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                            ),
                          ),
                        );
                      }
                    }

                    return FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(centerLat, centerLng),
                        initialZoom: 12.5,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.vmovexa.app',
                        ),
                        CircleLayer(circles: circles),
                        MarkerLayer(markers: markers),
                      ],
                    );
                  }),
                ),
                const SizedBox(height: 12),

                // Location Summary Card (matching Admin Panel CampaignGeofenceSummary)
                Obx(() {
                  final fences = controller.displayGeofences;
                  final ready = controller.eligibleDevicesCount;
                  final inside = controller.insideVehiclesCount;
                  final playing = controller.supportedDevicesCount;

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A8A).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded, color: Color(0xFF60A5FA), size: 14),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                fences.length > 1
                                    ? '${'geofence_title'.tr} (${fences.length})'
                                    : 'geofence_title'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (fences.isEmpty)
                          Text(
                            'geofence_no_locations'.tr,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                          )
                        else
                          ...fences.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final f = entry.value;
                            final name = f.label.isNotEmpty
                                ? f.label
                                : '${'geofence_selected_location'.tr} ${idx + 1}';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF60A5FA),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '$name · ${f.radiusKm.toStringAsFixed(1)} ${'km_short'.tr}',
                                      style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 11.5, fontWeight: FontWeight.w500),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        const Divider(color: Color(0xFF1E293B), height: 16),
                        // Ready devices · Buses inside · Playing devices
                        Text(
                          '${'geofence_ready'.tr}: $ready · ${'geofence_inside'.tr}: $inside · ${'geofence_playing'.tr}: $playing',
                          style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 10.5, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 12),

                // Live Targeting / Eligible devices telemetry (matching Admin Panel)
                Obx(() {
                  final elig = controller.eligibleDevicesCount;
                  final supp = controller.supportedDevicesCount;
                  final inside = controller.insideVehiclesCount;
                  final locs = controller.campaignLocations.value;
                  final vehicles = locs?.vehicles ?? const <TargetingVehicleModel>[];

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${'geofence_eligible'.tr}: $elig · ${'geofence_supported'.tr}: $supp · ${'geofence_inside'.tr}: $inside',
                          style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'geofence_preview_note'.tr,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                        ),
                        if (vehicles.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          const Divider(color: Color(0xFF1E293B), height: 1),
                          const SizedBox(height: 8),
                          Text(
                            '${'geofence_active_vehicles'.tr} (${vehicles.length})',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          ...vehicles.take(5).map((v) {
                            final isInside = v.state == 'inside';
                            final isSupp = v.supported;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.directions_bus_rounded,
                                          size: 13,
                                          color: isInside ? const Color(0xFF10B981) : Colors.white54,
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            v.busNumber.isNotEmpty
                                                ? v.busNumber
                                                : 'bus_num_hash'.trParams({'id': '${v.vehicleId ?? ''}'}),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (v.distanceM > 0) ...[
                                          Flexible(
                                            child: Padding(
                                              padding: const EdgeInsets.only(right: 6),
                                              child: Text(
                                                'gov_create.distance_m_away'.trParams({'meters': '${v.distanceM}'}),
                                                maxLines: 1,
                                                softWrap: false,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: AppColors.textMuted,
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],

                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 5,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: !isSupp
                                                  ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                                                  : (isInside
                                                  ? const Color(0xFF10B981)
                                                  : const Color(0xFFF59E0B))
                                                  .withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              !isSupp
                                                  ? 'geofence_upgrade'.tr
                                                  : (isInside
                                                  ? 'geofence_inside'.tr.toUpperCase()
                                                  : 'geofence_outside'.tr.toUpperCase()),
                                              maxLines: 1,
                                              softWrap: false,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: !isSupp
                                                    ? const Color(0xFFF87171)
                                                    : (isInside
                                                    ? const Color(0xFF34D399)
                                                    : const Color(0xFFFBBF24)),
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
          )
        else
          // 2B. Transit Corridors & Screen Inventory (for non-geofence campaigns)
          Container(
            padding: const EdgeInsets.all(16),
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
                    const Icon(Icons.directions_bus_outlined, size: 16, color: Color(0xFF3B82F6)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'gov_campaign_details.transit_routes'.tr.replaceAll('\n', ' ').toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A8A).withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    '${c.totalBuses} ${'buses_unit'.tr} · ${c.totalScreens} ${'screens_unit'.tr}',
                    style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 9.5, fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(color: AppColors.cardBorder, height: 24),

                // 4 Metrics Grid
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildMetricTile('${c.targets?.length ?? 1} ${'corridors_unit'.tr}', 'gov_campaign_details.selected_routes'.tr, const Color(0xFFCBD5E1))),
                        const SizedBox(width: 8),
                        Expanded(child: _buildMetricTile('${c.totalBuses} ${'buses_unit'.tr}', 'gov_campaign_details.transit_fleet'.tr, const Color(0xFF60A5FA))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _buildMetricTile('${c.totalScreens} ${'screens_unit'.tr}', 'gov_campaign_details.dooh_screens'.tr, const Color(0xFFA78BFA))),
                        const SizedBox(width: 8),
                        Expanded(child: _buildMetricTile('~${c.estimatedCommuters}', 'gov_campaign_details.daily_commuters'.tr, const Color(0xFF34D399))),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Live MQTT Telemetry Bar
                Obx(() {
                  final mqtt = controller.mqttStatus;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${'gov_campaign_details.transit_telemetry'.tr}: ${'gov_campaign_details.active_ready'.tr} | ${'gov_campaign_details.connected_displays'.tr}: ${mqtt['onlineDevices']} / ${mqtt['totalDevices']}',
                            style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 10.5, fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 12),
                // Assigned Corridors List
                Text(
                  '${'gov_campaign_details.assigned_corridors'.tr}:',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

              if (c.targets != null && c.targets!.isNotEmpty)
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: c.targets!.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final target = c.targets![idx];
                    final routeCode = target['route'] is Map ? target['route']['code'] : (target['route_code'] ?? 'RTE-${idx + 1}');
                    final routeName = target['route'] is Map ? target['route']['name'] : (target['route_name'] ?? target['fleet_name'] ?? 'transit_route'.tr);
                    final city = target['city'] ?? (target['route'] is Map ? target['route']['start_point'] : 'gov_campaign_details.city_corridor'.tr);
                    final fleetName = target['fleet_name'] ?? 'transit_operator'.tr;
                    final busesCount = target['vehicles_count'] ?? (target['vehicle_ids'] is List ? (target['vehicle_ids'] as List).length : 1);
                    final screensCount = target['screens_count'] ?? 1;

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Row(
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 85),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFF475569)),
                              ),
                              child: Text(
                                routeCode.toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  routeName.toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$city · ${'gov_campaign_details.operator'.tr}: $fleetName',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 92),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '$busesCount ${'buses_unit'.tr}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '$screensCount ${'screens_unit'.tr}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 10, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('gov_campaign_details.default_route_code'.tr, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'gov_campaign_details.city_center_corridors'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${c.totalBuses} ${'buses_unit'.tr} · ${c.totalScreens} ${'screens_unit'.tr}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
          ),
        ),
        ],
      ],
    );
  }

  // ==========================================
  // SECTION 3: SCHEDULE & BUDGET
  // ==========================================
  Widget _buildScheduleBudgetSection(GovCampaignModel c) {
    final total = c.totalAmount > 0 ? c.totalAmount.round() : c.baseBudget.round();
    final base = c.baseBudget.round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (c.advertisementConfigurations.isEmpty) ...[
        // 3A. Broadcast Schedule & Airtime Operating Window
        Container(
          padding: const EdgeInsets.all(16),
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
                  const Icon(Icons.calendar_today_outlined, size: 16, color: Color(0xFF3B82F6)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'gov_campaign_details.broadcast_schedule'.tr.replaceAll('\n', ' ').toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A8A).withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.4)),
                ),
                child: Text(
                  '${c.durationDays} ${'gov_campaign_details.days_unit'.tr} (${c.localizedDailyOperatingHoursDisplay})',
                  style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(color: AppColors.cardBorder, height: 24),

              // 4 Info Cards Grid
              Row(
                children: [
                  Expanded(
                    child: _buildScheduleInfoCard(
                      'gov_campaign_details.broadcast_start'.tr,
                      c.displayDates.split('–').first.trim(),
                      c.slotStartTime,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildScheduleInfoCard(
                      'gov_campaign_details.broadcast_end'.tr,
                      c.displayDates.split('–').length > 1 ? c.displayDates.split('–')[1].trim() : '',
                      c.slotEndTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildScheduleInfoCard(
                      'gov_campaign_details.repeat_active_days'.tr,
                      c.localizedRepeatFrequency,
                      '${c.selectedDaysList.length} ${'gov_campaign_details.of_7_days'.tr}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildScheduleInfoCard(
                      'gov_campaign_details.daily_slot_hours'.tr,
                      '${c.slotStartTime} – ${c.slotEndTime}',
                      c.localizedDailyOperatingHoursDisplay,
                      highlightSub: true,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // 24-Hour Visual Airtime Bar
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '00:00 (${'gov_campaign_details.night'.tr})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${'gov_campaign_details.active_slot'.tr}: ${c.slotStartTime} - ${c.slotEndTime}',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '24:00 (${'gov_campaign_details.midnight'.tr})',
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Track
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final totalWidth = constraints.maxWidth;
                        final leftFraction = max(0.0, c.startMinutes / 1440.0);
                        final widthFraction = max(0.05, min(1.0, c.diffMinutes / 1440.0));
                        final leftOffset = leftFraction * totalWidth;
                        final activeWidth = widthFraction * totalWidth;

                        return Container(
                          height: 10,
                          width: totalWidth,
                          decoration: BoxDecoration(
                            color: const Color(0xFF334155),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                left: leftOffset,
                                width: activeWidth,
                                top: 0,
                                bottom: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Timezone & Total Airtime
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${'gov_campaign_details.timezone'.tr}: ${c.timezoneDisplay}',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${'gov_campaign_details.total_airtime'.tr}: ~${c.totalAirtimeHours} ${'gov_campaign_details.hrs_unit'.tr}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 10.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),
        ],

        // 3B. Budget & Tax Invoice Breakdown
        Container(
          padding: const EdgeInsets.all(16),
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
                  const Icon(Icons.currency_rupee_rounded, size: 16, color: Color(0xFF10B981)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'gov_campaign_details.budget_breakdown'.tr.replaceAll('\n', ' ').toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF064E3B).withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                ),
                child: Text(
                  '${'gov_campaign_details.total_payable'.tr}: ₹$total',
                  style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(color: AppColors.cardBorder, height: 24),

              // Summary Cards Grid
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'gov_campaign_details.base_flight_invest'.tr.toUpperCase(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text('₹ $base', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (total - base != 0) ...[
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF334155)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'gov_campaign_details.taxes_surcharges'.tr.toUpperCase(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text('+ ₹ ${total - base}', style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF064E3B).withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5), width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'gov_campaign_details.total_payable'.tr.toUpperCase(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xFF34D399), fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text('₹ $total', style: const TextStyle(color: Color(0xFFA7F3D0), fontSize: 15, fontWeight: FontWeight.w900, fontFamily: 'monospace')),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Itemized Billing Ledger Table
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'gov_campaign_details.itemized_billing_ledger'.tr.toUpperCase(),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 8),
                    ...c.breakdownItems.map((item) {
                      final label = item['label'] ?? 'broadcast_fee_fallback'.tr;
                      final amount = double.tryParse(item['amount']?.toString() ?? '') ?? 0.0;
                      final type = item['type'] ?? 'base';
                      final isDiscount = type == 'discount' || amount < 0;
                      final isTax = type == 'tax';
                      final sign = isDiscount ? '- ' : (type == 'base' ? '' : '+ ');
                      final color = isDiscount ? const Color(0xFF34D399) : (isTax ? const Color(0xFFFBBF24) : Colors.white);

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                label.toString(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11.5),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              flex: 0,
                              child: Text('$sign₹ ${amount.abs().round()}', style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                            ),
                          ],
                        ),
                      );
                    }),
                    const Divider(color: Color(0xFF334155), height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'gov_campaign_details.grand_total_checkout'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 0,
                          child: Text('₹ $total', style: const TextStyle(color: Color(0xFF34D399), fontSize: 14, fontWeight: FontWeight.w900, fontFamily: 'monospace')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // SECTION 4: CLEARANCE & QR CODE
  // ==========================================
  Widget _buildClearanceQrSection(GovCampaignModel c) {
    final isPaid = c.isPaymentSettled;
    final isApproved = c.isApprovedStatus;
    final total = c.totalAmount > 0 ? c.totalAmount.round() : c.baseBudget.round();
    final isOfflinePayment = c.paymentMap != null &&
        (c.paymentMode == 'offline' ||
            c.paymentMap?['payment_mode']?.toString().toLowerCase() == 'offline' ||
            c.paymentMap?['offline_method'] != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4A. Customer Payment Checkout & Clearance Dispatch
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.35), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.share_outlined, size: 16, color: Color(0xFF6366F1)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'gov_campaign_details.customer_payment_checkout'.tr.replaceAll('\n', ' ').toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: isPaid ? const Color(0xFF064E3B).withValues(alpha: 0.5) : const Color(0xFF78350F).withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: isPaid ? const Color(0xFF10B981) : const Color(0xFFF59E0B)),
                ),
                child: Text(
                  isPaid
                      ? '● ${'gov_campaign_details.payment_settled'.tr}'
                      : !isApproved
                          ? '● ${'gov_campaign_details.approval_pending_locked'.tr}'
                          : '${'gov_campaign_details.awaiting_sanction'.tr}: ₹$total',
                  style: TextStyle(color: isPaid ? const Color(0xFF6EE7B7) : const Color(0xFFFCD34D), fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'gov_campaign_details.send_direct_checkout_desc'.tr,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
              ),
              const Divider(color: AppColors.cardBorder, height: 24),

              if (isPaid) ...[
                // Payment Settled Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF064E3B).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${'payment_of_prefix'.tr} ₹$total ${'gov_campaign_details.payment_cleared_ready'.tr}',
                              style: const TextStyle(color: Color(0xFFA7F3D0), fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      if (!c.isLiveBroadcast && !c.isPausedBroadcast) ...[
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () => controller.handleStartCampaign(),
                          icon: const Icon(Icons.play_arrow_rounded, size: 15, color: Colors.white),
                          label: Text(
                            'gov_campaign_details.launch_live'.tr,
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF059669),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Offline Settlement Details Card (only shown when settled via offline mode)
                if (isOfflinePayment) ...[
                  const SizedBox(height: 12),
                  Container(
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${'gov_campaign_details.settled_offline_mode'.tr}: ${c.localizedOfflineMethod.toUpperCase()}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(4)),
                                child: Text(
                                  '${'gov_campaign_details.ref'.tr}: ${c.paymentReference}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white70, fontSize: 9.5, fontFamily: 'monospace'),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (c.paymentRecordedAmount != null) _buildDataRow('amount_label'.tr, '₹${c.paymentRecordedAmount!.round()}'),
                        if (c.paymentBankName != null) _buildDataRow('gov_campaign_details.bank'.tr, c.paymentBankName!),
                        if (c.paymentChequeDateDisplay != null) _buildDataRow('gov_campaign_details.cheque_date'.tr, c.paymentChequeDateDisplay!),
                        if (c.paymentCollectorName != null) _buildDataRow('collected_by'.tr, c.paymentCollectorName!),
                        if (c.paymentTransactionId != null) _buildDataRow('transaction_id_label'.tr, c.paymentTransactionId!),
                        if (c.paymentVerifiedByName != null) _buildDataRow('gov_campaign_details.verified_by'.tr, c.paymentVerifiedByName!),
                        if (c.paymentSettledOnDisplay != null) _buildDataRow('gov_campaign_details.settled_on'.tr, c.paymentSettledOnDisplay!),
                        if (c.paymentRemarks != null && c.paymentRemarks!.trim().isNotEmpty)
                          _buildDataRow('remarks_label'.tr, c.paymentRemarks!),
                        if (c.paymentProofUrl != null) ...[
                          const SizedBox(height: 8),
                          if (RegExp(r'\.(png|jpe?g|webp|gif)(\?|$)', caseSensitive: false).hasMatch(c.paymentProofUrl!)) ...[
                            GestureDetector(
                              onTap: () => _openFullImageDialog(c.paymentProofUrl!),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(c.paymentProofUrl!, height: 140, width: double.infinity, fit: BoxFit.contain),
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          InkWell(
                            onTap: () => controller.handleOpenUrl(c.paymentProofUrl!),
                            child: Row(
                              children: [
                                const Icon(Icons.attach_file_rounded, size: 14, color: Color(0xFF60A5FA)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${'gov_campaign_details.payment_proof'.tr} (${'gov_campaign_details.open_proof'.tr})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ] else if (!isApproved) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded, color: Color(0xFFFBBF24), size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'approval_required_heading'.tr.toUpperCase(),
                              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'gov_campaign_details.approval_locked_desc'.trParams({'status': c.localizedStatus}),
                              style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Public Checkout URL Box
                Text(
                  '${'gov_campaign_details.public_checkout_url'.tr}:',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.publicCheckoutUrl,
                          style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10.5, fontFamily: 'monospace'),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => controller.handleCopyCheckoutUrl(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.copy_rounded, size: 12, color: Colors.white),
                              const SizedBox(width: 4),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 72),
                                child: Text(
                                  'common.copy'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // SMS Dispatch Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'gov_campaign_details.send_sms_checkout'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller.clientPhoneController,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                hintText: '+91 98765 43210',
                                hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
                                isDense: true,
                                filled: true,
                                fillColor: const Color(0xFF1E293B),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() {
                            final sending = controller.isSendingSms.value;
                            return ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              onPressed: sending ? null : () => controller.handleSendSms(),
                              child: sending
                                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 110),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text('send_sms_btn'.tr, maxLines: 1, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Email Dispatch Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'gov_campaign_details.send_email_invoice'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller.clientEmailController,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                hintText: 'nodal@dept.gov.in',
                                hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
                                isDense: true,
                                filled: true,
                                fillColor: const Color(0xFF1E293B),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() {
                            final sending = controller.isSendingEmail.value;
                            return ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              onPressed: sending ? null : () => controller.handleSendEmail(),
                              child: sending
                                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 110),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text('send_email_btn'.tr, maxLines: 1, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // WhatsApp Direct Share Button
                InkWell(
                  onTap: () => controller.handleShareWhatsapp(),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'gov_campaign_details.share_whatsapp'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Record Treasury / Sanction Callout
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF78350F).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFFFBBF24), size: 24),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'gov_campaign_details.offline_treasury_title'.tr,
                              style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'gov_campaign_details.offline_treasury_desc'.tr,
                              style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 4B. Dynamic QR Code Identity
        Container(
          padding: const EdgeInsets.all(16),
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
                  const Icon(Icons.qr_code_2_rounded, size: 16, color: Color(0xFF10B981)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'gov_campaign_details.qr_identity'.tr.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 5,),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF064E3B).withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                ),
                child: Text(
                  'gov_campaign_details.live_attribution'.tr,
                  style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(color: AppColors.cardBorder, height: 24),

              // QR Code and Details Row
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rendered QR Code
                    SizedBox(
                      width: 112,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: CustomPaint(
                              painter: DummyQrCodePainter(qrData: c.qrCodeId ?? c.qrCode ?? 'VMX-GOV'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'gov_campaign_details.total_scans'.tr.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5),
                                ),
                                Text(
                                  '${c.qrScansCount ?? 0}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Color(0xFF34D399), fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'gov_campaign_details.attribution_status'.tr.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5),
                                ),
                                Text(
                                  'gov_campaign_details.gps_iot_active'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'gov_campaign_details.unique_qr_id'.tr,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            c.qrCodeId ?? c.qrCode ?? 'VMX-QR-${c.campaignCode}',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'gov_campaign_details.gateway_redirect'.tr,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            c.trackingGatewayUrl,
                            style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10, fontFamily: 'monospace'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),

                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Action buttons: Share QR Link & Download QR
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF475569)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      icon: const Icon(Icons.share_outlined, size: 14, color: Colors.white70),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'gov_campaign_details.share_qr_link'.tr,
                          maxLines: 1,
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                      onPressed: () => controller.handleShareQr(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      icon: const Icon(Icons.download_rounded, size: 14, color: Colors.white),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'gov_campaign_details.download_qr'.tr,
                          maxLines: 1,
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                      onPressed: () => controller.handleCopyQrUrl(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 4C. Campaign Lifecycle & Verification Track
        Container(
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
                'gov_campaign_details.lifecycle_track'.tr.toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              const Divider(color: AppColors.cardBorder, height: 24),

              // Horizontal Stepper Track
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildLifecycleStep('gov_campaign_details.step_submitted'.tr, c.submittedOnDisplay, isDone: true, isCurrent: false),
                    _buildStepConnector(isDone: c.status != 'draft'),
                    _buildLifecycleStep(
                      'gov_campaign_details.step_under_review'.tr,
                      c.verifiedOnDisplay ?? (c.status == 'under review' ? 'status_in_progress'.tr : 'status_passed'.tr),
                      isDone: c.status != 'draft',
                      isCurrent: c.status == 'under review' || c.status == 'pending_approval',
                    ),
                    _buildStepConnector(isDone: c.isApprovedStatus),
                    _buildLifecycleStep(
                      'gov_campaign_details.step_approved'.tr,
                      c.approvedOnDisplay ?? (c.isApprovedStatus ? 'status_passed'.tr : 'pending'.tr),
                      isDone: c.isApprovedStatus,
                      isCurrent: false,
                    ),
                    _buildStepConnector(isDone: isPaid),
                    _buildLifecycleStep(
                      'gov_campaign_details.step_payment'.tr,
                      isPaid ? 'status_settled'.tr : 'pending'.tr,
                      isDone: isPaid,
                      isCurrent: c.isPaymentPending,
                    ),
                    _buildStepConnector(isDone: c.isLiveBroadcast || c.status == 'completed'),
                    _buildLifecycleStep(
                      'gov_campaign_details.step_live'.tr,
                      c.isLiveBroadcast ? 'status_active'.tr : (c.status == 'completed' ? 'status_finished'.tr : 'status_waiting_launch'.tr),
                      isDone: c.isLiveBroadcast || c.status == 'completed',
                      isCurrent: c.isLiveBroadcast,
                    ),
                    _buildStepConnector(isDone: c.status == 'completed'),
                    _buildLifecycleStep(
                      'gov_campaign_details.step_completed'.tr,
                      c.status == 'completed' ? 'status_finished'.tr : 'status_future'.tr,
                      isDone: c.status == 'completed',
                      isCurrent: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // FOOTER NAVIGATION (When single tab selected)
  // ==========================================
  Widget _buildFooterNav({String? prevTab, String? nextTab}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (prevTab != null)
              Flexible(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF475569)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 14, color: Colors.white70),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('gov_campaign_details.prev_section'.tr, maxLines: 1, style: const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                  onPressed: () => controller.updateTab(prevTab),
                ),
              )
            else
              const SizedBox.shrink(),
            const SizedBox(width: 8),
            Flexible(
              child: TextButton(
                onPressed: () => controller.updateTab('all'),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'gov_campaign_details.view_all_sections'.tr,
                    maxLines: 1,
                    style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (nextTab != null)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient:AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: Colors.white,
              ),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'gov_campaign_details.next_section'.tr,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              onPressed: () => controller.updateTab(nextTab),
            ),
          )
          /* ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('gov_campaign_details.next_section'.tr, maxLines: 1, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
            onPressed: () => controller.updateTab(nextTab),
          )*/
        else
          const SizedBox.shrink(),
      ],
    );
  }

  // ==========================================
  // HELPER WIDGETS
  // ==========================================
  Widget _buildDataRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile(String value, String label, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(color: valueColor, fontSize: 11.5, fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 9, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleInfoCard(String label, String val1, String val2, {bool highlightSub = false}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5, fontWeight: FontWeight.w500)),
          const SizedBox(height: 3),
          Text(val1, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 1),
          Text(
            val2,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: highlightSub ? const Color(0xFF60A5FA) : const Color(0xFF94A3B8),
              fontSize: 10,
              fontWeight: highlightSub ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLifecycleStep(String label, String date, {required bool isDone, required bool isCurrent}) {
    return Column(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone
                ? const Color(0xFF10B981)
                : (isCurrent ? const Color(0xFFF59E0B) : const Color(0xFF1E293B)),
            border: Border.all(
              color: isDone
                  ? const Color(0xFF10B981)
                  : (isCurrent ? const Color(0xFFFBBF24) : const Color(0xFF475569)),
              width: isCurrent ? 2 : 1,
            ),
          ),
          child: Icon(
            isDone ? Icons.check_rounded : (isCurrent ? Icons.bolt_rounded : Icons.circle),
            size: 14,
            color: isDone || isCurrent ? Colors.white : Colors.white24,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isCurrent ? const Color(0xFFFCD34D) : (isDone ? Colors.white : AppColors.textMuted),
            fontSize: 10,
            fontWeight: isDone || isCurrent ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          date,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5),
        ),
      ],
    );
  }

  Widget _buildStepConnector({required bool isDone}) {
    return Container(
      width: 24,
      height: 2,
      margin: const EdgeInsets.only(bottom: 24),
      color: isDone ? const Color(0xFF10B981) : const Color(0xFF334155),
    );
  }

  Color _getStatusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('running') || s.contains('live')) return const Color(0xFF10B981);
    if (s.contains('approved')) return const Color(0xFF3B82F6);
    if (s.contains('review')) return const Color(0xFFF59E0B);
    if (s.contains('pause')) return const Color(0xFFF59E0B);
    if (s.contains('reject')) return const Color(0xFFEF4444);
    if (s.contains('complete')) return const Color(0xFF64748B);
    return const Color(0xFF94A3B8);
  }

  // ==========================================
  // INDEPENDENT SCREEN ADVERTISEMENTS
  // ==========================================
  Widget _buildUnlinkedCreativeAssetsCard(List<Map<String, dynamic>> mediaList) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.video_library_outlined, size: 16, color: Color(0xFF6366F1)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'gov_campaign_details.creative_assets'.tr.replaceAll('\n', ' ').toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.35)),
                ),
                child: Text(
                  '${mediaList.length} ${'gov_campaign_details.attached_assets'.tr}',
                  style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          if (mediaList.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              alignment: Alignment.center,
              child: Text(
                'gov_campaign_details.no_assets'.tr,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
              ),
            )
          else
            Column(
              children: mediaList.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                final type = (item['type'] ?? 'Image').toString();
                final url = (item['url'] ?? '').toString();
                final name = (item['name'] ?? '${'asset_fallback_prefix'.tr} #${idx + 1}').toString();
                final resolution = (item['resolution'] ?? '1920 × 1080').toString();
                final duration = (item['duration'] ?? '').toString();
                final size = (item['size'] ?? '').toString();
                final ytId = item['ytId'] as String?;

                return Container(
                  margin: EdgeInsets.only(bottom: idx == mediaList.length - 1 ? 0 : 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${idx + 1}. $name',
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
                              _localizedMediaTypeBadge(type),
                              style: const TextStyle(color: Color(0xFFA5B4FC), fontSize: 9.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$resolution · $duration · $size',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                      ),
                      const SizedBox(height: 10),
                      if (type == 'Image' && url.isNotEmpty)
                        GestureDetector(
                          onTap: () => _openFullImageDialog(url),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              url,
                              width: double.infinity,
                              height: 150,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => TextButton.icon(
                                onPressed: () => controller.handleOpenUrl(url),
                                icon: const Icon(Icons.open_in_new_rounded, size: 14),
                                label: Text('open_media_btn'.tr, style: const TextStyle(fontSize: 11)),
                              ),
                            ),
                          ),
                        )
                      else if (type == 'Video')
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF60A5FA), size: 18),
                            label: Text('play_open_video_btn'.tr, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                            onPressed: () => controller.handleOpenUrl(url),
                          ),
                        )
                      else if (type == 'PDF')
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFEF4444), size: 18),
                            label: Text('gov_campaign_details.open_pdf'.tr, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                            onPressed: () => controller.handleOpenUrl(url),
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
                              ytId != null ? 'gov_campaign_details.watch_yt'.tr : 'gov_campaign_details.visit_link'.tr,
                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () => controller.handleOpenUrl(url),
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

  Widget _buildIndependentAdsSection(GovCampaignModel c) {
    final ads = c.advertisementConfigurations;
    if (ads.isEmpty) return const SizedBox.shrink();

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
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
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
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isOpen ? const Color(0xFF3B82F6).withValues(alpha: 0.7) : AppColors.cardBorder,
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
                            _buildAdCreativeThumbnail(primaryMedia),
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
                                    _localizedAdScreensLabel(ad),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _localizedAdScheduleSummary(ad),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              isOpen ? Icons.remove_rounded : Icons.add_rounded,
                              color: AppColors.textSecondary,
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
                            _buildAdMediaPlaylistBox(ad),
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

  Widget _buildAdCreativeThumbnail(CampaignMediaAsset? asset) {
    if (asset == null || (asset.fileUrl ?? '').trim().isEmpty) {
      return Container(
        width: 72,
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.cardBorder),
        ),
        alignment: Alignment.center,
        child: Text(
          'gov_emergency.no_media_badge'.tr,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold),
        ),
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
          errorBuilder: (_, _, _) => _mediaFallbackIcon(Icons.play_circle_fill_rounded, 'gov_campaign_details.yt_badge'.tr),
        ),
      );
    }
    if (isVideo) {
      return _mediaFallbackIcon(Icons.play_circle_fill_rounded, 'gov_campaign_video'.tr);
    }
    if (isPdf) {
      return _mediaFallbackIcon(Icons.picture_as_pdf_rounded, 'gov_campaign_pdf'.tr);
    }
    return GestureDetector(
      onTap: () => _openFullImageDialog(resolvedUrl),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          resolvedUrl,
          width: 72,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _mediaFallbackIcon(Icons.broken_image_outlined, 'gov_campaign_details.img_badge'.tr),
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
        border: Border.all(color: AppColors.cardBorder),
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

  Widget _buildAdMediaPlaylistBox(CampaignAdConfigModel ad) {
    final items = ad.media;
    return Obx(() {
      final showPlaylist = controller.expandedPlaylistAdIds.contains(ad.id);
      return Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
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
                      color: AppColors.textSecondary,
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
                    ? Text('no_media_attached'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 11))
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
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              children: [
                                _buildAdCreativeThumbnail(asset),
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
                                        '${_localizedMediaTypeLower(mType)} / ${'seconds_count'.trParams({'sec': '$dur'})}${asset.fileSize != null ? ' / ${GovernmentDashboardController.localizedMediaSize(asset.fileSize!)}' : ''}${asset.resolution != null ? ' / ${asset.resolution}' : ''}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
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
                                        _openFullImageDialog(resolved);
                                      } else {
                                        controller.handleOpenUrl(resolved);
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

  Widget _buildAdGeoLocationsBox(CampaignAdConfigModel ad) {
    final zones = ad.geofences;
    final validZones = zones.where((z) => z.latitude != null && z.longitude != null).toList();
    return Obx(() {
      final showGeo = controller.expandedGeoAdIds.contains(ad.id);
      return Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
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
                      color: AppColors.textSecondary,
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
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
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
                                border: Border.all(color: AppColors.cardBorder),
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
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                                    ),
                                  ],
                                  const SizedBox(height: 3),
                                  Text(
                                    'geo_coords_summary'.trParams({
                                      'radius': radiusKm,
                                      'lat': latStr,
                                      'lng': lngStr,
                                    }),
                                    style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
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

  Widget _buildAdScheduleDeliveryBox(CampaignAdConfigModel ad) {
    return Obx(() {
      final showSchedule = controller.expandedScheduleAdIds.contains(ad.id);
      final scheduleText = ad.scheduleType == 'shift' ? _localizedAdShiftLabel(ad) : 'exact_slot_label'.tr;
      final runningTimeText = '${ad.startTime} – ${ad.endTime}${ad.endsNextDay ? ' (${'gov_campaign_details.plus_1d'.tr})' : ''}';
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
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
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
                      color: AppColors.textSecondary,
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
                            value: _localizedAdScreensLabel(ad),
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
                            value: _localizedAdPriority(ad.priority),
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
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5, fontWeight: FontWeight.w600),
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

  void _openFullImageDialog(String url) {
    if (url.isEmpty) return;
    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: InteractiveViewer(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 42),
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Get.back(),
              child: Text('close'.tr, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  String _localizedMediaTypeBadge(String type) {
    switch (type.trim().toLowerCase()) {
      case 'video':
        return 'gov_campaign_video'.tr;
      case 'pdf':
        return 'gov_campaign_pdf'.tr;
      case 'url':
        return 'gov_campaign_url'.tr;
      case 'image':
        return 'gov_campaign_image'.tr;
      default:
        return type.toUpperCase();
    }
  }

  String _localizedMediaTypeLower(String mType) {
    switch (mType.trim().toLowerCase()) {
      case 'video':
        return 'video_media_type'.tr;
      case 'pdf':
        return 'gov_campaign_pdf'.tr;
      case 'url':
        return 'gov_campaign_url'.tr;
      case 'image':
        return 'gov_emergency.type_image'.tr;
      default:
        return mType;
    }
  }

  String _localizedAdScreensLabel(CampaignAdConfigModel ad) {
    final labels = <String, String>{
      'front': 'gov_campaign_details.screen_front'.tr,
      'left': 'gov_campaign_details.screen_left'.tr,
      'right': 'gov_campaign_details.screen_right'.tr,
      'rear': 'gov_campaign_details.screen_rear'.tr,
      'emergency': 'emergency'.tr,
    };
    final list = ad.screenPositions.isNotEmpty ? ad.screenPositions : [ad.screenPosition];
    return '${list.map((p) => labels[p] ?? p).join(', ')} ${'gov_campaign_details.screen_suffix'.tr}';
  }

  String _localizedAdShiftLabel(CampaignAdConfigModel ad) {
    switch (ad.operationalShift) {
      case 'morning':
        return 'morning_shift'.tr;
      case 'evening':
        return 'evening_shift'.tr;
      case 'night':
        return 'gov_campaign_details.shift_night'.tr;
      case 'full_transit':
        return 'shift_full_transit'.tr;
      case 'all_day':
        return 'shift_24_7'.tr;
      default:
        return ad.operationalShift ?? 'gov_campaign_details.shift_fallback'.tr;
    }
  }

  String _localizedAdScheduleSummary(CampaignAdConfigModel ad) {
    final suffix = ad.endsNextDay ? ' (${'gov_campaign_details.plus_1_day'.tr})' : '';
    final hasWindow = ad.startTime.isNotEmpty || ad.endTime.isNotEmpty;
    final windowText = '${ad.startTime.isNotEmpty ? ad.startTime : '-'}–${ad.endTime.isNotEmpty ? ad.endTime : '-'}';
    if (ad.scheduleType == 'shift') {
      final shift = _localizedAdShiftLabel(ad);
      return hasWindow ? '$shift · $windowText$suffix' : shift;
    }
    return hasWindow ? '${'exact_slot_label'.tr} · $windowText' : 'exact_slot_label'.tr;
  }

  String _localizedAdPriority(String priority) {
    switch (priority.trim().toLowerCase()) {
      case 'low':
        return 'low'.tr;
      case 'normal':
        return 'normal'.tr;
      case 'high':
        return 'high'.tr;
      case 'urgent':
        return 'urgent'.tr;
      case 'emergency':
        return 'emergency'.tr;
      default:
        return priority;
    }
  }
}

// Vector QR Code Painter
class DummyQrCodePainter extends CustomPainter {
  final String qrData;
  DummyQrCodePainter({this.qrData = 'VMX-GOV'});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final blackPaint = Paint()..color = const Color(0xFF0F172A);
    const int gridSize = 21;
    final double cellSize = size.width / gridSize;

    void drawFinderPattern(int startRow, int startCol) {
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 7; c++) {
          final isBorder = r == 0 || r == 6 || c == 0 || c == 6;
          final isCenter = r >= 2 && r <= 4 && c >= 2 && c <= 4;
          if (isBorder || isCenter) {
            canvas.drawRect(
              Rect.fromLTWH((startCol + c) * cellSize, (startRow + r) * cellSize, cellSize, cellSize),
              blackPaint,
            );
          }
        }
      }
    }

    drawFinderPattern(0, 0);
    drawFinderPattern(0, gridSize - 7);
    drawFinderPattern(gridSize - 7, 0);

    final seed = qrData.hashCode;
    final rng = Random(seed);

    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        final inTL = r < 7 && c < 7;
        final inTR = r < 7 && c >= gridSize - 7;
        final inBL = r >= gridSize - 7 && c < 7;
        if (inTL || inTR || inBL) continue;

        if (r == 6 || c == 6) {
          if ((r + c) % 2 == 0) {
            canvas.drawRect(Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize), blackPaint);
          }
        } else {
          if (rng.nextBool()) {
            canvas.drawRect(Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize), blackPaint);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant DummyQrCodePainter oldDelegate) => oldDelegate.qrData != qrData;
}
