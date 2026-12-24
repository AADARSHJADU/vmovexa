import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/custom_button.dart';
import '../../../../../data/models/work_order_model.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../controllers/technician_request_details_controller.dart';

class TechnicianRequestDetailsView
    extends GetView<TechnicianRequestDetailsController> {
  const TechnicianRequestDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Get.back(result: controller.hasMutated);
      },
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Column(
            children: [
              // Top App Bar
              _buildTopAppBar(p),

              // Body
              Expanded(
                child: controller.canView
                    ? Obx(() {
                        if (controller.isLoading.value &&
                            controller.order.value == null) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CircularProgressIndicator(
                                  color: Color(0xFF6366F1),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'loading_work_order_details'.tr,
                                  style: TextStyle(
                                    color: p.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        final order = controller.order.value;
                        if (order == null) {
                          return _buildNotFound(p);
                        }

                        return RefreshIndicator(
                          color: const Color(0xFF6366F1),
                          backgroundColor: p.cardBg,
                          onRefresh: controller.fetchOrderDetails,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 1. Header Card + Actions (Edit / Rate / Verified Rating)
                                _buildHeaderCard(context, p, order),
                                const SizedBox(height: 16),

                                // 2. 4-Stat Overview Grid (Admin Panel Exact Match)
                                _buildOverviewGrid(p, order),
                                const SizedBox(height: 16),

                                // 3. Initial Request Description
                                _buildDescriptionCard(p, order),
                                const SizedBox(height: 14),

                                // 4. Central Dispatch Instructions
                                _buildInstructionsCard(p, order),
                                const SizedBox(height: 14),

                                // 5. Resolution Findings (when present)
                                if (order.resolutionNotes != null &&
                                    order.resolutionNotes!.trim().isNotEmpty) ...[
                                  _buildResolutionFindingsCard(p, order),
                                  const SizedBox(height: 14),
                                ],

                                // 6. Assigned Technician Card
                                _buildTechnicianCard(p, order.technician),
                                const SizedBox(height: 14),

                                // 7. Client Service Rating (when rated)
                                if (order.rating != null && order.rating! > 0) ...[
                                  _buildRatingCard(p, order),
                                  const SizedBox(height: 14),
                                ],

                                // 8. Complete Activity Logs & Audit Trail Timeline
                                _buildActivityAuditTrailCard(p, order),
                                const SizedBox(height: 30),
                              ],
                            ),
                          ),
                        );
                      })
                    : _buildAccessDenied(p),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopAppBar(FleetOpPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomBackButton(
            onTap: () => Get.back(result: controller.hasMutated),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'work_order_details_title'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: p.textPrimary, size: 22),
            onPressed: () => controller.fetchOrderDetails(),
            tooltip: 'refresh_order'.tr,
          ),
        ],
      ),
    );
  }

  Widget _buildAccessDenied(FleetOpPalette p) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.cardBorder),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.vpn_key_outlined, color: Color(0xFFF59E0B), size: 42),
              const SizedBox(height: 12),
              Text(
                'access_denied_title'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'no_permission_tech_requests'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'back_to_technician_requests'.tr,
                onTap: () => Get.back(result: controller.hasMutated),
                height: 44,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotFound(FleetOpPalette p) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline_rounded, color: p.textMuted, size: 46),
            const SizedBox(height: 12),
            Text(
              'work_order_not_found'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'back_to_technician_requests'.tr,
              onTap: () => Get.back(result: controller.hasMutated),
              width: 220,
              height: 44,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, FleetOpPalette p, WorkOrderModel order) {
    final sla = order.computeSlaStatus();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                order.code,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'monospace',
                ),
              ),
              _buildUrgencyBadge(p, order.urgency),
              _buildStatusCapsule(p, order.status),
              if (sla != null) _buildSlaPill(p, sla),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${'issue_category_prefix'.tr} ${order.issueCategory} • ${'created_prefix'.tr} ${controller.formatExactDateTime(order.requestedAt)}',
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 11.5,
              height: 1.35,
            ),
          ),

          if (order.canEdit || order.canRate || (order.rating != null && order.rating! > 0)) ...[
            const SizedBox(height: 14),
            if (order.canEdit)
              CustomButton(
                text: 'edit_work_order'.tr,
                prefixIcon: const Icon(Icons.edit_outlined, size: 15, color: Colors.white),
                onTap: controller.openEditOrder,
                height: 44,
              ),
            if (order.canRate) ...[
              if (order.canEdit) const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _showRateDialog(context),
                child: Container(
                  width: double.infinity,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'rate_technician_btn'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (order.rating != null && order.rating! > 0) ...[
              if (order.canEdit) const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: p.greenPillBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: p.green.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_rounded, color: p.greenText, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'verified_rating_final'.trParams({
                        'rating': order.rating!.toStringAsFixed(
                          order.rating! % 1 == 0 ? 0 : 1,
                        ),
                      }),
                      style: TextStyle(
                        color: p.greenText,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  /// 4-Stat Overview Grid (Exact match to AdminTechRequestDetailsPage.jsx L356-398)
  Widget _buildOverviewGrid(FleetOpPalette p, WorkOrderModel order) {
    final techName = order.technician?.name.trim() ?? '';
    final hasTech = techName.isNotEmpty;
    final sla = order.computeSlaStatus();

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.85,
      children: [
        // 1. Target Depot
        _buildOverviewItem(
          p,
          title: 'target_depot_label'.tr.toUpperCase(),
          titleColor: p.textMuted,
          valueWidget: Text(
            order.depotName.isNotEmpty ? order.depotName : '—',
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        // 2. Target Vehicle
        _buildOverviewItem(
          p,
          title: 'target_vehicle_label'.tr.toUpperCase(),
          titleColor: p.blueText,
          valueWidget: Text(
            order.busNumber.isNotEmpty ? order.busNumber : '—',
            style: TextStyle(
              color: p.blueText,
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        // 3. Assigned Technician
        _buildOverviewItem(
          p,
          title: 'assigned_technician_title'.tr.toUpperCase(),
          titleColor: p.purpleText,
          valueWidget: Text(
            hasTech ? techName : 'wo_status_submitted'.tr,
            style: TextStyle(
              color: hasTech ? p.textPrimary : p.amberText,
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        // 4. Resolution SLA
        _buildOverviewItem(
          p,
          title: 'resolution_sla_label'.tr.toUpperCase(),
          titleColor: p.amberText,
          valueWidget: sla != null
              ? _buildSlaPill(p, sla)
              : Text(
                  'wo_status_submitted'.tr,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildOverviewItem(
    FleetOpPalette p, {
    required String title,
    required Color titleColor,
    required Widget valueWidget,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              color: titleColor,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          valueWidget,
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(FleetOpPalette p, WorkOrderModel order) {
    return _buildSectionCard(
      p,
      icon: Icons.description_outlined,
      iconColor: p.blueText,
      title: 'initial_request_desc'.tr,
      child: _ExpandableText(
        value: order.description.isNotEmpty
            ? order.description
            : 'not_provided_label'.tr,
      ),
    );
  }

  Widget _buildInstructionsCard(FleetOpPalette p, WorkOrderModel order) {
    return _buildSectionCard(
      p,
      icon: Icons.build_outlined,
      iconColor: p.blueText,
      title: 'central_dispatch_instructions'.tr,
      titleColor: p.blueText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ExpandableText(
            value: (order.instructions != null && order.instructions!.trim().isNotEmpty)
                ? order.instructions!
                : 'not_provided_label'.tr,
          ),
          if (order.assignedByName != null &&
              order.assignedByName!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '${'dispatched_by_label'.tr} ${order.assignedByName}${order.assignedByEmail != null && order.assignedByEmail!.isNotEmpty ? ' (${order.assignedByEmail})' : ''}',
              style: TextStyle(
                color: p.textMuted,
                fontSize: 10.5,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResolutionFindingsCard(FleetOpPalette p, WorkOrderModel order) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.greenPillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: p.green.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle_outline_rounded, color: p.greenText, size: 17),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'resolution_findings_title'.tr.toUpperCase(),
                  style: TextStyle(
                    color: p.greenText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              if (order.resolvedAt != null && order.resolvedAt!.trim().isNotEmpty)
                Text(
                  '(${controller.formatExactDateTime(order.resolvedAt)})',
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: p.green.withValues(alpha: 0.3), height: 1),
          const SizedBox(height: 10),
          _ExpandableText(value: order.resolutionNotes!),
          if (order.resolvedByName != null &&
              order.resolvedByName!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${'verified_closed_by'.tr} ${order.resolvedByName}',
              style: TextStyle(
                color: p.textMuted,
                fontSize: 10.5,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTechnicianCard(FleetOpPalette p, WorkOrderTechnician? tech) {
    final name = tech?.name.trim() ?? '';
    final hasTech = name.isNotEmpty;
    final initial = hasTech ? name[0].toUpperCase() : 'T';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'assigned_technician_title'.tr.toUpperCase(),
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: hasTech ? AppTheme.primaryGradient : null,
                  color: hasTech ? null : p.fieldBg,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: hasTech ? Colors.white : p.textMuted,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasTech ? name : 'wo_status_submitted'.tr,
                      style: TextStyle(
                        color: hasTech ? p.textPrimary : p.amberText,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (hasTech &&
                        (tech!.phone.isNotEmpty || tech.email.isNotEmpty)) ...[
                      const SizedBox(height: 2),
                      Text(
                        tech.phone.isNotEmpty ? tech.phone : tech.email,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 11.5,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                    if (hasTech && tech!.certLevel.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        tech.certLevel,
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 10,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (hasTech && tech!.phone.isNotEmpty) ...[
            const SizedBox(height: 12),
            CustomButton(
              text: '${'call'.tr} (${name.split(' ').first})',
              prefixIcon: const Icon(Icons.call_rounded, size: 15, color: Colors.white),
              onTap: controller.callTechnician,
              height: 42,
            ),
          ],
        ],
      ),
    );
  }

  /// Client Service Rating Card (matches AdminTechRequestDetailsPage.jsx L459-529)
  Widget _buildRatingCard(FleetOpPalette p, WorkOrderModel order) {
    final r = order.rating!;
    final rLabel = r == 5
        ? 'exceptional_5_service'.tr
        : r >= 4
            ? 'very_good_service'.tr
            : 'satisfactory_service'.tr;
    final techName = (order.technician?.name.trim().isNotEmpty == true)
        ? order.technician!.name
        : 'technician'.tr;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.amberPillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.amber.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: p.amber.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.star_rounded, color: p.amberText, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'client_rating_title'.tr.toUpperCase(),
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.amber.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${r.toStringAsFixed(0)}.0 / 5.0',
                            style: TextStyle(
                              color: p.amberText,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${'verified_rating_for_tech'.tr} $techName',
                      style: TextStyle(color: p.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ...List.generate(
                5,
                (i) => Icon(
                  Icons.star_rounded,
                  size: 20,
                  color: (i + 1) <= r ? p.amberText : p.borderStrong,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  rLabel,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (order.ratingTags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: order.ratingTags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: p.amber.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: p.amber.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded, size: 12, color: p.amberText),
                          const SizedBox(width: 4),
                          Text(
                            tag,
                            style: TextStyle(
                              color: p.amberText,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (order.ratingComment != null &&
              order.ratingComment!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              child: _ExpandableText(value: '"${order.ratingComment}"'),
            ),
          ],
          if (order.ratedByName != null || order.ratedAt != null) ...[
            const SizedBox(height: 8),
            Text(
              '${'rated_by_label'.tr} ${order.ratedByName ?? '—'} • ${controller.formatExactDateTime(order.ratedAt)}',
              style: TextStyle(
                color: p.textMuted,
                fontSize: 10.5,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Complete Activity Logs & Audit Trail (matches AdminTechRequestDetailsPage.jsx L531-670)
  Widget _buildActivityAuditTrailCard(FleetOpPalette p, WorkOrderModel order) {
    final activities = order.timeline;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.history_rounded, color: Colors.white, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'activity_audit_trail'.tr.toUpperCase(),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'activity_audit_trail_sub'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${activities.length} ${'events_suffix'.tr}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: p.cardBorder, height: 1),
          const SizedBox(height: 14),

          if (activities.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Text(
                'no_activity_logs_recorded'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted, fontSize: 12),
              ),
            )
          else
            Column(
              children: [
                for (int i = 0; i < activities.length; i++)
                  _buildActivityLogCard(
                    p,
                    log: activities[i],
                    isLast: i == activities.length - 1,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildActivityLogCard(
    FleetOpPalette p, {
    required WorkOrderTimelineEntry log,
    required bool isLast,
  }) {
    final kind = controller.eventKind(log.event, log.description);
    final eventLabel = controller.eventBadgeLabel(kind);
    final eventColor = _eventColor(kind);

    final actorName = log.isSystemActor
        ? 'system_actor'.tr
        : (log.actorName.isNotEmpty ? log.actorName : 'actor_unavailable'.tr);
    final actorRoleLabel = controller.roleBadgeLabel(log.actorRole, log.isSystemActor);
    final actorInitial = (log.isSystemActor
            ? 'S'
            : (actorName.isNotEmpty ? actorName[0] : 'U'))
        .toUpperCase();

    final relTime = controller.formatRelativeTime(log.timestamp);
    final exactTime = controller.formatExactDateTime(log.timestamp);
    final auditEntries = controller.extractAuditEntries(log.properties);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Vertical Timeline Connector & Dot
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: eventColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.cardBg, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Activity Card
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 14),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Actor Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Center(
                          child: Text(
                            actorInitial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  actorName,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: p.cardBg,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: p.cardBorder),
                                  ),
                                  child: Text(
                                    actorRoleLabel,
                                    style: TextStyle(
                                      color: p.textBody,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (log.actorEmail.isNotEmpty || log.actorId.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Wrap(
                                spacing: 6,
                                children: [
                                  if (log.actorEmail.isNotEmpty)
                                    Text(
                                      log.actorEmail,
                                      style: TextStyle(
                                        color: p.textMuted,
                                        fontSize: 10,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  if (log.actorId.isNotEmpty)
                                    Text(
                                      '${'id_prefix'.tr}${log.actorId}',
                                      style: TextStyle(
                                        color: p.textMuted,
                                        fontSize: 10,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Timestamp Bar (Relative + Exact)
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: p.bluePillBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.access_time_rounded, size: 11, color: p.blueText),
                            const SizedBox(width: 4),
                            Text(
                              relTime,
                              style: TextStyle(
                                color: p.blueText,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          exactTime,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 10,
                            fontFamily: 'monospace',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Event & Severity Badges
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: eventColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: eventColor.withValues(alpha: 0.45)),
                        ),
                        child: Text(
                          eventLabel,
                          style: TextStyle(
                            color: eventColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (log.severity.isNotEmpty &&
                          log.severity.toUpperCase() != 'INFO')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: p.redPillBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: p.red.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            log.severity.toUpperCase(),
                            style: TextStyle(
                              color: p.redText,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Description
                  _ExpandableText(
                    value: log.description.isNotEmpty
                        ? log.description
                        : 'work_order_event_recorded'.tr,
                  ),

                  // Audit Snapshot Properties
                  if (auditEntries.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'audit_snapshot_label'.tr.toUpperCase(),
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: auditEntries
                                .map(
                                  (item) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: p.fieldBg,
                                      borderRadius: BorderRadius.circular(7),
                                      border: Border.all(color: p.cardBorder),
                                    ),
                                    child: Text(
                                      '${item['label']}: ${item['value']}',
                                      style: TextStyle(
                                        color: p.textBody,
                                        fontSize: 10,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _eventColor(String kind) {
    switch (kind) {
      case 'created':
      case 'resolved':
        return const Color(0xFF10B981);
      case 'assigned':
        return const Color(0xFF60A5FA);
      case 'on_site':
        return const Color(0xFFF59E0B);
      case 'rejected':
        return const Color(0xFFF43F5E);
      default:
        return const Color(0xFF818CF8);
    }
  }

  Widget _buildSectionCard(
    FleetOpPalette p, {
    required IconData icon,
    required Color iconColor,
    required String title,
    Color? titleColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 17),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: titleColor ?? p.textPrimary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: p.cardBorder, height: 1),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildSlaPill(FleetOpPalette p, WorkOrderSlaResult sla) {
    Color color;
    Color bg;
    switch (sla.kind) {
      case 'resolved':
        color = p.greenText;
        bg = p.greenPillBg;
        break;
      case 'overdue':
        color = p.redText;
        bg = p.redPillBg;
        break;
      case 'urgent':
        color = p.amberText;
        bg = p.amberPillBg;
        break;
      default:
        color = p.blueText;
        bg = p.bluePillBg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        controller.formatSlaText(sla),
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildUrgencyBadge(FleetOpPalette p, String urgency) {
    final key = urgency.toLowerCase().trim();
    Color color;
    Color bg;

    switch (key) {
      case 'critical':
        color = p.redText;
        bg = p.redPillBg;
        break;
      case 'high':
        color = p.amberText;
        bg = p.amberPillBg;
        break;
      case 'normal':
        color = p.blueText;
        bg = p.bluePillBg;
        break;
      case 'low':
        color = p.textSecondary;
        bg = p.subtleOverlay;
        break;
      default:
        color = p.textSecondary;
        bg = p.subtleOverlay;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        '${controller.urgencyLabel(urgency)} ${'priority_suffix'.tr}',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatusCapsule(FleetOpPalette p, String status) {
    final key = status.toLowerCase().trim();
    Color bg;
    Color border;
    Color text;
    bool showPulse = false;

    switch (key) {
      case 'submitted':
        bg = p.amberPillBg;
        border = p.amber;
        text = p.amberText;
        showPulse = true;
        break;
      case 'approved':
        bg = p.purplePillBg;
        border = p.purple;
        text = p.purpleText;
        break;
      case 'dispatched':
        bg = p.bluePillBg;
        border = p.blue;
        text = p.blueText;
        break;
      case 'on_site':
        bg = p.amberPillBg;
        border = p.amber;
        text = p.amberText;
        showPulse = true;
        break;
      case 'resolved':
        bg = p.greenPillBg;
        border = p.green;
        text = p.greenText;
        break;
      case 'closed':
        bg = p.subtleOverlay;
        border = p.borderStrong;
        text = p.textBody;
        break;
      case 'rejected':
        bg = p.redPillBg;
        border = p.red;
        text = p.redText;
        break;
      default:
        bg = p.subtleOverlay;
        border = p.borderStrong;
        text = p.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border.withValues(alpha: 0.65)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showPulse) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: text, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            controller.statusLabel(status),
            style: TextStyle(
              color: text,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showRateDialog(BuildContext context) {
    final p = context.flt;
    final selectedRating = 5.obs;
    final selectedTags = <String>[].obs;
    final commentCtrl = TextEditingController();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: p.cardBorder)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'rate_technician_btn'.tr,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: p.textMuted),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (idx) {
                      final star = idx + 1;
                      return IconButton(
                        icon: Icon(
                          Icons.star_rounded,
                          size: 34,
                          color: star <= selectedRating.value
                              ? const Color(0xFFFBBF24)
                              : p.borderStrong,
                        ),
                        onPressed: () => selectedRating.value = star,
                      );
                    }),
                  )),
              const SizedBox(height: 12),
              Obx(() => Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: TechnicianRequestDetailsController.suggestedRatingTags
                        .map((tag) {
                      final active = selectedTags.contains(tag);
                      return GestureDetector(
                        onTap: () {
                          if (active) {
                            selectedTags.remove(tag);
                          } else {
                            selectedTags.add(tag);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: active ? AppTheme.primaryGradient : null,
                            color: active ? null : p.fieldBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: active ? Colors.transparent : p.cardBorder,
                            ),
                          ),
                          child: Text(
                            _ratingTagLabel(tag),
                            style: TextStyle(
                              color: active ? Colors.white : p.textBody,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  )),
              const SizedBox(height: 14),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                style: TextStyle(color: p.textPrimary, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'rating_comment_hint'.tr,
                  hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
                  filled: true,
                  fillColor: p.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: p.inputBorder),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Obx(() => CustomButton(
                    text: 'submit_rating_btn'.tr,
                    isLoading: controller.isSubmittingRating.value,
                    onTap: () async {
                      final ok = await controller.submitTechnicianRating(
                        rating: selectedRating.value,
                        comment: commentCtrl.text,
                        tags: selectedTags.toList(),
                      );
                      if (ok) {
                        Get.back();
                      }
                    },
                    height: 46,
                  )),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    ).whenComplete(() => commentCtrl.dispose());
  }

  String _ratingTagLabel(String tag) {
    switch (tag) {
      case 'Punctual SLA':
        return 'rating_tag_punctual_sla'.tr;
      case 'Fast Issue Resolution':
        return 'rating_tag_fast_resolution'.tr;
      case 'High Technical Skill':
        return 'rating_tag_high_skill'.tr;
      case 'Clear Communication':
        return 'rating_tag_clear_comm'.tr;
      case 'Neat Wiring & Display Calibration':
        return 'rating_tag_neat_wiring'.tr;
      case 'Thorough Hardware Testing':
        return 'rating_tag_thorough_testing'.tr;
      case 'Clean On-Site Protocol':
        return 'rating_tag_clean_protocol'.tr;
      case 'Zero Rekeying Required':
        return 'rating_tag_zero_rekeying'.tr;
      default:
        return tag;
    }
  }
}

class _ExpandableText extends StatefulWidget {
  final String value;

  const _ExpandableText({required this.value});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    final canToggle = widget.value.length > 220;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.value,
          maxLines: canToggle && !_expanded ? 4 : null,
          overflow: canToggle && !_expanded
              ? TextOverflow.ellipsis
              : TextOverflow.visible,
          style: TextStyle(
            color: p.textSecondary,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        if (canToggle) ...[
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Text(
              _expanded ? 'show_less'.tr : 'show_more'.tr,
              style: TextStyle(
                color: p.blueText,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
