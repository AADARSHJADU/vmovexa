import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/finance_palette.dart';
import '../controller/manage_subscription_controller.dart';
import '../model/subscription_model.dart';

class ManageSubscriptionView extends GetView<ManageSubscriptionController> {
  const ManageSubscriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          physics: const BouncingScrollPhysics(),
          children: [
            // Back link
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: controller.onBackPressed,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  color: Colors.transparent,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back, color: p.blueSoftText, size: 15),
                      const SizedBox(width: 6),
                      Text(
                        'back_to_subscriptions'.tr,
                        style: TextStyle(
                          color: p.blueSoftText,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Organization Top Profile Card with Actions
            Obx(() => _buildOrganizationHeaderCard(p)),
            const SizedBox(height: 12),

            // 4 Top KPI Stat Cards
            _buildKpiCardsRow(p),
            const SizedBox(height: 12),

            // Sub-Tabs Navigation (Exact 3 Tabs)
            _buildSubTabBar(p),
            const SizedBox(height: 14),

            // Active Tab Content (flows inside the main screen ListView)
            Obx(() {
              switch (controller.selectedTabIndex.value) {
                case 1:
                  return _buildDepotsTab(p);
                case 2:
                  return _buildBillingTab(p);
                case 0:
                default:
                  return _buildOverviewTab(p);
              }
            }),
          ],
        ),
      ),
    );
  }

  // ---------------- Organization Top Header Card with Actions ----------------
  Widget _buildOrganizationHeaderCard(FinPalette p) {
    return Container(
      width: double.infinity,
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Company Avatar / Logo
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: controller.logoUrl == null || controller.logoUrl!.isEmpty
                      ? AppTheme.primaryGradient
                      : null,
                  color: controller.subscription.avatarColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.border),
                  image: controller.logoUrl != null && controller.logoUrl!.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(controller.logoUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: controller.logoUrl == null || controller.logoUrl!.isEmpty
                    ? Text(
                        controller.subscription.initials,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                      )
                    : null,
              ),
              const SizedBox(width: 12),

              // Title, Code & Status Badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            controller.companyName,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.bluePillBg,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            controller.companyCode,
                            style: TextStyle(
                              color: p.blueText,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.locationText.isNotEmpty ? controller.locationText : 'fin_country_india'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // Status and Payment badges
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        // Organization Status Badge
                        _buildStatusBadge(controller.currentStatus.value),

                        // Payment Status Badge
                        _buildPaymentStatusBadge(p, controller.isPaid),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 10),

          // Action Buttons Bar (Edit, Approve, Suspend/Reactivate, Reset Pass)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // 1. Edit Tenant Button (Styled with primaryGradient)
              GestureDetector(
                onTap: controller.onEditTenant,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.gradientBlue.withValues(alpha: 0.35),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.edit, color: Colors.white, size: 13),
                      const SizedBox(width: 5),
                      Text(
                        'btn_edit_tenant'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Approve Application (if pending)
              if (controller.currentStatus.value == SubscriptionStatus.pendingApproval)
                GestureDetector(
                  onTap: controller.isActionLoading.value ? null : controller.onApproveTenant,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: p.greenPillBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: p.green.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline, color: p.green, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          'approve_tenant'.tr,
                          style: TextStyle(color: p.green, fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),

              // 3. Suspend / Reactivate Status Toggle
              GestureDetector(
                onTap: controller.isActionLoading.value ? null : controller.onToggleStatus,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: controller.currentStatus.value == SubscriptionStatus.suspended
                        ? p.greenPillBg
                        : p.redPillBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: controller.currentStatus.value == SubscriptionStatus.suspended
                          ? p.green.withValues(alpha: 0.35)
                          : p.red.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        controller.currentStatus.value == SubscriptionStatus.suspended
                            ? Icons.play_arrow_outlined
                            : Icons.block_outlined,
                        color: controller.currentStatus.value == SubscriptionStatus.suspended
                            ? p.green
                            : p.red,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        controller.currentStatus.value == SubscriptionStatus.suspended
                            ? 'reactivate_btn'.tr
                            : 'suspend_btn'.tr,
                        style: TextStyle(
                          color: controller.currentStatus.value == SubscriptionStatus.suspended
                              ? p.green
                              : p.red,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 4. Reset Admin Password
              GestureDetector(
                onTap: controller.onResetAdminPassword,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: p.btnMutedBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_reset, color: p.textSecondary, size: 13),
                      const SizedBox(width: 4),
                      Text(
                        'reset_pwd_btn'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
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

  // ---------------- 4 Top KPI Stat Cards Row ----------------
  Widget _buildKpiCardsRow(FinPalette p) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          // 1. Subscription Plan
          _buildKpiCard(
            p: p,
            title: 'subscription_plan_lbl'.tr,
            icon: Icons.confirmation_number_outlined,
            iconColor: p.indigoSoftText,
            mainValue: controller.hasSubscriptionOrPlan ? controller.planName : 'no_plan_selected'.tr,
            subText: controller.hasSubscriptionOrPlan
                ? '₹${controller.planMonthlyPrice.toStringAsFixed(0)} ${'fin_per_mo_short'.tr} • ${'monthly_saas'.tr}'
                : 'not_subscribed'.tr,
            subTextColor: controller.hasSubscriptionOrPlan ? p.green : p.textMuted,
          ),
          const SizedBox(width: 10),

          // 2. Payment Status
          _buildKpiCard(
            p: p,
            title: 'payment_status_lbl'.tr,
            icon: controller.isPaid ? Icons.check_circle_outline : Icons.pending_actions,
            iconColor: controller.isPaid ? p.green : p.amber,
            mainValue: controller.isPaid ? 'status_paid'.tr : 'payment_pending_status'.tr,
            subText: controller.isPaid ? 'settled_in_good_standing'.tr : 'invoice_payment_pending'.tr,
            subTextColor: controller.isPaid ? p.green : p.amber,
          ),
          const SizedBox(width: 10),

          // 3. Fleet Vehicles
          _buildKpiCard(
            p: p,
            title: 'fleet_vehicles_lbl'.tr,
            icon: Icons.directions_bus_outlined,
            iconColor: p.blueSoftText,
            mainValue: '${controller.busUsed} / ${controller.busLimit}',
            subText: '${controller.busRemaining} ${'slots_free'.tr}',
            subTextColor: p.blueSoftText,
          ),
          const SizedBox(width: 10),

          // 4. Depots & Coverage
          _buildKpiCard(
            p: p,
            title: 'depots_coverage_lbl'.tr,
            icon: Icons.storefront_outlined,
            iconColor: p.cyanText,
            mainValue: '${controller.depotUsed} / ${controller.depotLimit} ${'depots'.tr}',
            subText: '${controller.depotRemaining} ${'slots_free'.tr} • ${controller.locationText}',
            subTextColor: p.cyanText,
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required FinPalette p,
    required String title,
    required IconData icon,
    required Color iconColor,
    required String mainValue,
    required String subText,
    required Color subTextColor,
  }) {
    return Container(
      width: 175,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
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
                  title.toUpperCase(),
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: iconColor, size: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            mainValue,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            subText,
            style: TextStyle(
              color: subTextColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ---------------- Sub-Tabs Bar (3 Tabs Only) ----------------
  Widget _buildSubTabBar(FinPalette p) {
    return Obx(() {
      // Saare observables yahin, Obx ke build ke andar read karo
      final selected = controller.selectedTabIndex.value;
      final depotsCount = controller.depotsList.length;
      final invoicesCount = controller.invoicesList.length;

      final tabs = <_SubTab>[
        _SubTab(0, 'overview_tab'.tr, Icons.description_outlined),
        _SubTab(1, '${'depots_tab'.tr} ($depotsCount)', Icons.directions_bus_outlined),
        _SubTab(2, '${'invoices_tab'.tr} ($invoicesCount)', Icons.receipt_long_outlined),
      ];

      return SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: tabs.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final tab = tabs[i];
            final isActive = selected == tab.index;

            return GestureDetector(
              onTap: () => controller.selectTab(tab.index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: isActive ? AppTheme.primaryGradient : null,
                  color: isActive ? null : p.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isActive ? Colors.transparent : p.cardBorder,
                  ),
                  boxShadow: isActive
                      ? [
                    BoxShadow(
                      color: AppTheme.gradientBlue.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab.icon,
                      size: 14,
                      color: isActive ? Colors.white : p.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tab.label,
                      style: TextStyle(
                        color: isActive ? Colors.white : p.textMuted,
                        fontSize: 11.5,
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }
/*  Widget _buildSubTabBar() {
    final tabs = [
      {'index': 0, 'label': 'overview_tab'.tr, 'icon': Icons.description_outlined},
      {
        'index': 1,
        'label': '${'depots_tab'.tr} (${controller.depotsList.length})',
        'icon': Icons.directions_bus_outlined
      },
      {
        'index': 2,
        'label': '${'invoices_tab'.tr} (${controller.invoicesList.length})',
        'icon': Icons.receipt_long_outlined
      },
    ];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final tab = tabs[i];
          final tabIndex = tab['index'] as int;
          final isActive = controller.selectedTabIndex.value == tabIndex;

          return Obx((){
            return  GestureDetector(
              onTap: () => controller.selectTab(tabIndex),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: isActive ? AppTheme.primaryGradient : null,
                  color: isActive ? null : kCardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isActive ? Colors.transparent : kBorder,
                  ),
                  boxShadow: isActive
                      ? [
                    BoxShadow(
                      color: const Color(0xFF1C68FD).withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      tab['icon'] as IconData,
                      size: 14,
                      color: isActive ? Colors.white : const Color(0xFF94A3B8),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tab['label'] as String,
                      style: TextStyle(
                        color: isActive ? Colors.white : const Color(0xFF94A3B8),
                        fontSize: 11.5,
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }*/

  // =========================================================================
  // TAB 1: ORGANIZATION OVERVIEW (Clean Company & Sub Quota Parity)
  // =========================================================================
  Widget _buildOverviewTab(FinPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Company & Administrator Card
        _buildSectionCard(
          p: p,
          title: 'company_admin_title'.tr,
          icon: Icons.person_outline,
          iconColor: p.blueSoftText,
          child: Column(
            children: [
              _buildDetailRow(p, 'lbl_admin_name'.tr, controller.adminName),
              _buildDetailRow(p, 'common_email'.tr, controller.adminEmail),
              _buildDetailRow(p, 'common_phone'.tr, controller.adminPhone),
              if (controller.adminEnrollmentNo != null)
                _buildDetailRow(p, 'lbl_enrollment_id'.tr, controller.adminEnrollmentNo!),
              _buildDetailRow(p, 'lbl_location'.tr, controller.locationText),
              _buildDetailRow(p, 'lbl_office_address'.tr, controller.officeAddress),
              _buildDetailRow(p, 'lbl_gstin'.tr, controller.gstin.isNotEmpty ? controller.gstin : '—'),
              _buildDetailRow(p, 'lbl_cin'.tr, controller.cin.isNotEmpty ? controller.cin : '—'),
              _buildDetailRow(p, 'joined_date_lbl'.tr, controller.joinedDate, isLast: true),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 2. Subscription & Account Card
        _buildSectionCard(
          p: p,
          title: 'sub_account_title'.tr,
          icon: Icons.confirmation_number_outlined,
          iconColor: p.indigoSoftText,
          trailingBadge: controller.companyCode,
          child: controller.hasSubscriptionOrPlan
              ? _buildActiveSubscriptionSection(p)
              : _buildUnsubscribedSection(p),
        ),
      ],
    );
  }

  Widget _buildActiveSubscriptionSection(FinPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Active Plan Banner
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: p.cardInnerBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.borderSubtle),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            controller.planName,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _buildPaymentStatusBadge(p, controller.isPaid),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${'lbl_purchased'.tr} ${controller.formattedPurchasedDate}',
                      style: TextStyle(color: p.textMuted, fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${'lbl_renewal'.tr} ${controller.formattedRenewalDate}',
                      style: TextStyle(color: p.textBody, fontSize: 10.5, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${controller.planMonthlyPrice.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: p.green,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'per_month'.tr,
                    style: TextStyle(color: p.textMuted, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Plan Quotas vs Current Usage Header
        Row(
          children: [
            Expanded(
              child: Text(
                'quotas_usage_title'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'active_allocated_lbl'.tr,
                maxLines: 1,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: TextStyle(
                  color: p.textMuted,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // 1. Buses / Fleet Vehicles Progress Bar
        _buildQuotaProgressCard(
          p: p,
          title: 'fleet_vehicles_buses'.tr,
          icon: Icons.directions_bus_outlined,
          color: p.blue,
          used: controller.busUsed,
          limit: controller.busLimit,
          remaining: controller.busRemaining,
          percent: controller.busPercent,
        ),

        const SizedBox(height: 8),

        // 2. Drivers Progress Bar
        _buildQuotaProgressCard(
          p: p,
          title: 'tab_drivers'.tr,
          icon: Icons.badge_outlined,
          color: p.green,
          used: controller.driverUsed,
          limit: controller.driverLimit,
          remaining: controller.driverRemaining,
          percent: controller.driverPercent,
        ),

        const SizedBox(height: 8),

        // 3. Depots & Garages Progress Bar
        _buildQuotaProgressCard(
          p: p,
          title: 'depots_garages_lbl'.tr,
          icon: Icons.storefront_outlined,
          color: p.cyanText,
          used: controller.depotUsed,
          limit: controller.depotLimit,
          remaining: controller.depotRemaining,
          percent: controller.depotPercent,
        ),

        const SizedBox(height: 8),

        // 4. Fleet Operators Progress Bar
        _buildQuotaProgressCard(
          p: p,
          title: 'fleet_operators_lbl'.tr,
          icon: Icons.supervised_user_circle_outlined,
          color: p.indigoSoftText,
          used: controller.operatorUsed,
          limit: controller.operatorLimit,
          remaining: controller.operatorRemaining,
          percent: controller.operatorPercent,
        ),

        const SizedBox(height: 12),
        Divider(color: p.divider, height: 1),
        const SizedBox(height: 10),

        // Portal Slug Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'portal_slug_lbl'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 11.5),
            ),
            Text(
              controller.portalSlug,
              style: TextStyle(
                color: p.textBody,
                fontSize: 11.5,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuotaProgressCard({
    required FinPalette p,
    required String title,
    required IconData icon,
    required Color color,
    required int used,
    required int limit,
    required int remaining,
    required double percent,
  }) {
    final barColor = percent >= 0.9
        ? p.red
        : percent >= 0.75
            ? p.amber
            : color;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.cardInnerBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Text(
                '$used / $limit',
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: p.slateBorder,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 5,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$remaining ${'slots_free'.tr}',
                style: TextStyle(color: p.textMuted, fontSize: 10),
              ),
              Text(
                '${'plan_limit_cap'.tr} $limit',
                style: TextStyle(color: p.textMuted, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUnsubscribedSection(FinPalette p) {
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
          Row(
            children: [
              Icon(Icons.info_outline, color: p.amber, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'no_subscription_assigned_title'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'no_sub_assigned_desc'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 11, height: 1.4),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: p.borderSubtle),
            ),
            child: Text(
              'locked_quotas_note'.tr,
              style: TextStyle(color: p.amberText, fontSize: 10.5),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 2: DEPOT & FLEET ROSTER (Exact Admin Panel Parity)
  // =========================================================================
  Widget _buildDepotsTab(FinPalette p) {
    final depots = controller.depotsList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'registered_depots_title'.tr.toUpperCase(),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.blue.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        '${depots.length} ${'active_in_db'.tr}',
                        style: TextStyle(
                          color: p.blueText,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'registered_depots_desc'.tr,
                  maxLines: 2,
                  style: TextStyle(color: p.textMuted, fontSize: 10.5),
                ),
              ],
            ),

          ],
        ),

        const SizedBox(height: 12),

        // If empty
        if (depots.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.cardBorder),
              boxShadow: p.cardShadows,
            ),
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: p.bluePillBg,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Icon(Icons.storefront_outlined, color: p.blueSoftText, size: 24),
                ),
                const SizedBox(height: 12),
                Text(
                  'no_depots_yet_title'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'no_depots_yet_desc'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textMuted, fontSize: 11, height: 1.4),
                ),
              ],
            ),
          )
        else
          ...depots.map((d) => _buildDepotCard(p, d)),
      ],
    );
  }

  Widget _buildDepotCard(FinPalette p, TenantDepotItem d) {
    final isOp = d.status.toLowerCase() == 'operational';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    d.name,
                    style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: p.badgeNeutralBg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      d.code,
                      style: TextStyle(color: p.textMuted, fontSize: 9.5, fontFamily: 'monospace'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isOp ? p.greenPillBg : p.redPillBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              d.status.toUpperCase(),
              style: TextStyle(
                color: isOp ? p.greenText : p.redText,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            d.address,
            style: TextStyle(color: p.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildDepotStatBox(p, 'capacity_lbl'.tr, '${d.capacity}'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDepotStatBox(p, 'parked_lbl'.tr, '${d.currentParked}'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDepotStatBox(
                  p,
                  'ev_bays_lbl'.tr,
                  '${d.evChargers}',
                  valueColor: p.green,
                ),
              ),
            ],
          ),
          if (d.contactPhone.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.phone_outlined, color: p.textMuted, size: 12),
                const SizedBox(width: 4),
                Text(
                  d.contactPhone,
                  style: TextStyle(color: p.textBody, fontSize: 10.5, fontFamily: 'monospace'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDepotStatBox(FinPalette p, String label, String value, {Color? valueColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: p.cardInnerBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(color: p.textMuted, fontSize: 9.5),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? p.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 3: BILLING & TAX INVOICES (Exact Admin Panel Parity)
  // =========================================================================
  Widget _buildBillingTab(FinPalette p) {
    final invoices = controller.invoicesList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Summary Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder),
            boxShadow: p.cardShadows,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.blue.withValues(alpha: 0.3)),
                ),
                child: Icon(Icons.receipt_long_outlined, color: p.blueSoftText, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            controller.hasSubscriptionOrPlan
                                ? controller.planName
                                : 'no_subscription_plan'.tr,
                            style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '₹${controller.planMonthlyPrice.toStringAsFixed(0)}${'fin_per_mo_compact'.tr}',
                          style: TextStyle(
                            color: p.green,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${'billed_to_lbl'.tr} ${controller.companyName}',
                      style: TextStyle(color: p.textMuted, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _buildPaymentStatusBadge(p, controller.isPaid),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Invoices Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'tax_invoices_title'.tr.toUpperCase(),
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: p.bluePillBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${invoices.length}',
                    style: TextStyle(color: p.blueText, fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            Text(
              '${'showing_lbl'.tr} ${invoices.length} ${'invoices_lbl'.tr}',
              style: TextStyle(color: p.textMuted, fontSize: 10.5),
            ),
          ],
        ),

        const SizedBox(height: 10),

        if (invoices.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.cardBorder),
              boxShadow: p.cardShadows,
            ),
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: p.amberPillBg,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Icon(Icons.receipt_outlined, color: p.amber, size: 24),
                ),
                const SizedBox(height: 12),
                Text(
                  'no_invoices_found_title'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'no_invoices_found_desc'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textMuted, fontSize: 11, height: 1.4),
                ),
              ],
            ),
          )
        else
          ...invoices.map((inv) => _buildInvoiceCard(p, inv)),
      ],
    );
  }

  Widget _buildInvoiceCard(FinPalette p, TenantInvoiceItem inv) {
    final isPaid = inv.status == 'paid';
    final isOverdue = inv.status == 'overdue';

    final badgeColor = isPaid
        ? p.green
        : isOverdue
            ? p.red
            : p.amber;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      inv.code,
                      style: TextStyle(
                        color: p.blueSoftText,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => controller.copyToClipboard(inv.code, 'invoice_code_copied'.tr),
                      child: Icon(Icons.copy, color: p.textMuted, size: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  inv.issuedAt.isNotEmpty ? inv.issuedAt.split('T').first : '—',
                  style: TextStyle(color: p.textMuted, fontSize: 10.5),
                ),
                const SizedBox(height: 2),
                Text(
                  inv.type.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(color: p.textBody, fontSize: 10, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${inv.total.toStringAsFixed(0)}',
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  inv.status.toUpperCase(),
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- Shared Components & Badges ----------------
  Widget _buildSectionCard({
    required FinPalette p,
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
    String? trailingBadge,
  }) {
    return Container(
      width: double.infinity,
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
          Column(
            // mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: iconColor, size: 15),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              if (trailingBadge != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: p.bluePillBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    trailingBadge,
                    style: TextStyle(
                      color: p.blueText,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildDetailRow(FinPalette p, String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: p.textMuted, fontSize: 11.5),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(SubscriptionStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: status.badgeBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: status.color.withValues(alpha: 0.4)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: status.color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildPaymentStatusBadge(FinPalette p, bool isPaid) {
    final color = isPaid ? p.greenText : p.amberText;
    final bg = isPaid ? p.greenPillBg : p.amberPillBg;
    final text = isPaid ? 'status_paid'.tr : 'payment_pending_status'.tr;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
class _SubTab {
  final int index;
  final String label;
  final IconData icon;
  const _SubTab(this.index, this.label, this.icon);
}