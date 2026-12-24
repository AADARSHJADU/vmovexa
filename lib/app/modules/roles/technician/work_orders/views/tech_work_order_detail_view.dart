import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/work_order_model.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/tech_palette.dart';
import '../../utils/technician_l10n.dart';
import '../controller/tech_work_order_detail_controller.dart';
import 'work_order_resolution_sheet.dart';

class TechWorkOrderDetailView extends GetView<TechWorkOrderDetailController> {
  const TechWorkOrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: p.navBg,
        foregroundColor: p.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.iconPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Obx(() {
          final ord = controller.order.value;
          return Text(
            ord != null ? ord.code : 'work_order_details'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
          );
        }),
        actions: [
          IconButton(
            tooltip: 'refresh'.tr,
            icon: Icon(Icons.refresh_rounded, color: p.iconSecondary),
            onPressed: () => controller.fetchDetail(),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.order.value == null) {
            return Center(
              child: CircularProgressIndicator(color: p.indigo),
            );
          }

          final order = controller.order.value;
          if (order == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline_rounded, color: p.redText, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'work_order_not_found'.tr,
                      style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'work_order_not_found_desc'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.fieldBg,
                        foregroundColor: p.textPrimary,
                      ),
                      child: Text('back_to_work_orders'.tr),
                    ),
                  ],
                ),
              ),
            );
          }

          final sla = controller.slaInfo;
          final isResolved = order.status.toLowerCase() == 'resolved' ||
              order.status.toLowerCase() == 'completed' ||
              order.status.toLowerCase() == 'closed';
          final isOnSite = order.status.toLowerCase() == 'on_site' ||
              order.status.toLowerCase() == 'in_progress';
          final isDispatched = order.status.toLowerCase() == 'dispatched' ||
              order.status.toLowerCase() == 'submitted' ||
              order.status.toLowerCase() == 'approved';

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Top Header Banner
                      _buildHeaderBanner(p, order, sla),
                      const SizedBox(height: 14),

                      // 2. Field Execution Lifecycle Stepper
                      _buildLifecycleStepper(p, order),
                      const SizedBox(height: 14),

                      // 3. Issue & Symptoms Card
                      _buildIssueSymptomsCard(p, order),
                      const SizedBox(height: 14),

                      // 4. Resolution Summary Card (when resolution notes exist)
                      if (order.resolutionNotes != null &&
                          order.resolutionNotes!.trim().isNotEmpty) ...[
                        _buildResolutionSummaryCard(p, order),
                        const SizedBox(height: 14),
                      ],

                      // 4b. Client Performance Review Card (if rated)
                      if (order.rating != null && order.rating! > 0) ...[
                        _buildClientRatingCard(p, order),
                        const SizedBox(height: 14),
                      ],

                      // 5. Target Vehicle Information Card
                      _buildVehicleCard(p, order),
                      const SizedBox(height: 14),

                      // 6. Maintenance Depot Location Card
                      _buildDepotCard(p, order),
                      const SizedBox(height: 14),

                      // 6b. Fleet & Depot Operations Contacts
                      if (_hasOperationsContacts(order)) ...[
                        _buildOperationsContactsCard(p, order),
                        const SizedBox(height: 14),
                      ],

                      // 6c. Requesting Tenant Contact
                      if (order.requestedByName != null &&
                          order.requestedByName!.trim().isNotEmpty) ...[
                        _buildRequesterContactCard(p, order),
                        const SizedBox(height: 14),
                      ],

                      // 7. Activity Logs & Audit History
                      _buildAuditTrailCard(p, order),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Action Bar
              _buildBottomActionBar(p, order, isDispatched, isOnSite, isResolved),
            ],
          );
        }),
      ),
    );
  }

  // 1. Top Header Banner (Code, SLA, Badges, Date)
  Widget _buildHeaderBanner(TechPalette p, WorkOrderModel order, Map<String, dynamic> sla) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.indigoPillBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.indigo.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          order.code,
                          style: TextStyle(
                            color: p.indigoText,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: controller.copyCode,
                        child: Icon(Icons.copy_rounded, color: p.indigoText, size: 14),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildUrgencyPill(p, order.urgency),
              const Spacer(),
              _buildStatusPill(p, order.status),
            ],
          ),
          const SizedBox(height: 10),

          // SLA countdown pill
          if (sla['text'] != null && sla['text'] != '—') ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: sla['bg'] as Color? ?? Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: (sla['color'] as Color? ?? Colors.transparent).withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (sla['icon'] != null) ...[
                    Icon(sla['icon'] as IconData, size: 13, color: sla['color'] as Color?),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    sla['text'].toString(),
                    style: TextStyle(
                      color: sla['color'] as Color? ?? p.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Assigned on date & assigned by
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 12, color: p.textSubtle),
              const SizedBox(width: 5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'assigned_on'.tr} ${order.dispatchedAt != null ? TechnicianL10n.formatDateTime(DateTime.parse(order.dispatchedAt!), includeSeconds: true) : '—'}',
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (order.assignedByName != null && order.assignedByName!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${'by'.tr} ${order.assignedByName}',
                        style: TextStyle(color: p.textBody, fontSize: 11, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 4 Header Summary Tiles (Target Bus, Company, Operating Fleet, Field Site)
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 2.5,
            children: [
              _buildSummaryTile(
                p: p,
                label: 'target_bus_label'.tr,
                value: order.busNumber,
                accentColor: p.blueText,
                isMonospace: true,
              ),
              _buildSummaryTile(
                p: p,
                label: 'company_label'.tr,
                value: order.organizationName?.isNotEmpty == true
                    ? order.organizationName!
                    : 'not_available'.tr,
                accentColor: p.textSecondary,
              ),
              _buildSummaryTile(
                p: p,
                label: 'operating_fleet'.tr,
                value: order.fleetName?.isNotEmpty == true
                    ? order.fleetName!
                    : 'not_available'.tr,
                accentColor: p.textSecondary,
              ),
              _buildSummaryTile(
                p: p,
                label: 'field_site'.tr,
                value: order.depotName.isNotEmpty
                    ? order.depotName
                    : 'main_transit_yard'.tr,
                accentColor: p.greenText,
                icon: Icons.pin_drop_outlined,
                onTap: controller.openDepotInMaps,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTile({
    required TechPalette p,
    required String label,
    required String value,
    required Color accentColor,
    IconData? icon,
    bool isMonospace = false,
    VoidCallback? onTap,
  }) {
    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: p.isDark ? 0.1 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 11, color: accentColor),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              fontFamily: isMonospace ? 'monospace' : null,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: card,
    );
  }

  // 2. Field Execution Lifecycle Stepper (3 Stages)
  Widget _buildLifecycleStepper(TechPalette p, WorkOrderModel order) {
    final status = order.status.toLowerCase();
    final step1Done = true;
    final step2Done = status == 'on_site' || status == 'resolved' || status == 'completed' || status == 'closed';
    final step2Active = status == 'on_site' || status == 'in_progress';
    final step3Done = status == 'resolved' || status == 'completed' || status == 'closed';
    final step3Active = status == 'resolved';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline_rounded, color: p.cyanText, size: 18),
              const SizedBox(width: 8),
              Text(
                'field_execution_lifecycle'.tr.toUpperCase(),
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Stepper Grid
          Row(
            children: [
              Expanded(
                child: _buildStepItem(
                  p: p,
                  title: '1. ${'dispatched'.tr}',
                  subtitle: order.dispatchedAt != null ? _formatTime(order.dispatchedAt!) : 'recorded'.tr,
                  isDone: step1Done,
                  isActive: false,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStepItem(
                  p: p,
                  title: '2. ${'arrived_on_site'.tr}',
                  subtitle: order.onSiteAt != null
                      ? _formatTime(order.onSiteAt!)
                      : (step2Done ? 'recorded'.tr : 'pending_arrival'.tr),
                  isDone: step2Done,
                  isActive: step2Active,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStepItem(
                  p: p,
                  title: '3. ${'resolved_tested'.tr}',
                  subtitle: order.resolvedAt != null
                      ? _formatTime(order.resolvedAt!)
                      : (step3Done ? 'recorded'.tr : 'pending'.tr),
                  isDone: step3Done,
                  isActive: step3Active,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required TechPalette p,
    required String title,
    required String subtitle,
    required bool isDone,
    required bool isActive,
  }) {
    Color borderColor;
    Color bgColor;
    if (isActive) {
      borderColor = p.cyan;
      bgColor = p.cyanPillBg;
    } else if (isDone) {
      borderColor = p.green.withValues(alpha: 0.4);
      bgColor = p.greenPillBg;
    } else {
      borderColor = p.cardBorder;
      bgColor = p.inputBg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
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
                    color: isActive ? p.textPrimary : (isDone ? p.greenText : p.textSecondary),
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isDone)
                Icon(Icons.check_circle_rounded, size: 12, color: p.greenText)
              else if (isActive)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: p.cyan,
                    shape: BoxShape.circle,
                  ),
                )
              else
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    border: Border.all(color: p.textFaint),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(color: p.textSubtle, fontSize: 9.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // 3. Issue & Symptoms Card
  Widget _buildIssueSymptomsCard(TechPalette p, WorkOrderModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, color: p.indigoText, size: 18),
              const SizedBox(width: 8),
              Text(
                'issue_symptoms'.tr.toUpperCase(),
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Category Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: p.indigoPillBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: p.indigo.withValues(alpha: 0.3)),
            ),
            child: Text(
              TechnicianL10n.displayWorkOrderCategory(order.issueCategory),
              style: TextStyle(color: p.indigoText, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),

          // Reported Problem Description
          Text(
            'reported_problem'.tr,
            style: TextStyle(color: p.textBody, fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.cardBorder),
            ),
            child: Text(
              order.description.isNotEmpty ? order.description : 'no_desc_provided'.tr,
              style: TextStyle(color: p.textBody, fontSize: 12, height: 1.4),
            ),
          ),

          // Special Instructions (if any)
          if (order.instructions != null && order.instructions!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'special_instructions'.tr,
              style: TextStyle(color: p.textBody, fontSize: 11, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              child: Text(
                order.instructions!,
                style: TextStyle(color: p.amberText, fontSize: 12, height: 1.4),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // 4. Resolution Summary Card (if resolved)
  Widget _buildResolutionSummaryCard(TechPalette p, WorkOrderModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.greenPillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.green.withValues(alpha: 0.4), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle_rounded, color: p.greenText, size: 20),
              const SizedBox(width: 8),
              Text(
                'work_order_resolved'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (order.resolvedAt != null)
            Text(
              '${'completed_on'.tr} ${order.resolvedAt}',
              style: TextStyle(color: p.textSecondary, fontSize: 11),
            ),

          if (order.resolutionNotes != null && order.resolutionNotes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                order.resolutionNotes!,
                style: TextStyle(color: p.textBody, fontSize: 11.5, height: 1.3),
              ),
            ),
          ],

          if (order.partsReplaced.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'parts_replaced_optional'.tr,
              style: TextStyle(color: p.textSecondary, fontSize: 10.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: order.partsReplaced.map((part) {
                return Chip(
                  label: Text(part, style: TextStyle(color: p.textPrimary, fontSize: 10)),
                  backgroundColor: p.fieldBg,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  // 5. Target Vehicle Card
  Widget _buildVehicleCard(TechPalette p, WorkOrderModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.directions_bus_rounded, color: p.cyanText, size: 18),
              const SizedBox(width: 8),
              Text(
                'target_vehicle'.tr.toUpperCase(),
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Bus Registration
          _buildInfoRow(
            p: p,
            label: 'bus_registration'.tr,
            value: order.busNumber,
            isHighlight: true,
          ),
          if (order.vehicleModel != null && order.vehicleModel!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'chassis_model'.tr,
              value: order.vehicleModel!,
            ),
          ],
          if (order.organizationName != null && order.organizationName!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'company_organization_label'.tr,
              value: order.organizationName!,
            ),
          ],
          if (order.vehicleType != null && order.vehicleType!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'vehicle_type_label'.tr,
              value: TechnicianL10n.displayVehicleType(order.vehicleType),
            ),
          ],
          if (order.fleetName != null && order.fleetName!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'operating_fleet'.tr,
              value: order.fleetName!,
            ),
          ],
          if (order.fleetType != null && order.fleetType!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'fleet_type_label'.tr,
              value: order.fleetType!,
            ),
          ],
          if (order.assignedRoute != null && order.assignedRoute!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'assigned_route_label'.tr,
              value: order.assignedRoute!,
            ),
          ],
          if (order.vin != null && order.vin!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'vin_chassis_label'.tr,
              value: order.vin!,
            ),
          ],
        ],
      ),
    );
  }

  // 4b. Client Performance Review Card (if rated)
  Widget _buildClientRatingCard(TechPalette p, WorkOrderModel order) {
    final score = order.rating ?? 0;
    final filledStars = score.round().clamp(0, 5);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.ratingBannerBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.amber.withValues(alpha: 0.35), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: p.amber.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.star_rounded, color: p.amberText, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'client_performance_review'.tr.toUpperCase(),
                      style: TextStyle(
                        color: p.amberText,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'verified_customer_feedback'.tr,
                      style: TextStyle(color: p.amberText, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.inputBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.amber.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...List.generate(
                      5,
                      (i) => Icon(
                        i < filledStars ? Icons.star_rounded : Icons.star_border_rounded,
                        size: 13,
                        color: i < filledStars ? p.amberText : p.textFaint,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${score.toStringAsFixed(1)} / 5',
                      style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (order.ratingComment != null && order.ratingComment!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.amber.withValues(alpha: 0.25)),
              ),
              child: Text(
                '"${order.ratingComment!.trim()}"',
                style: TextStyle(
                  color: p.textBody,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  height: 1.35,
                ),
              ),
            ),
          ],
          if (order.ratingTags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: order.ratingTags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.amberPillBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.amber.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_rounded, size: 12, color: p.amberText),
                      const SizedBox(width: 4),
                      Text(
                        tag,
                        style: TextStyle(color: p.amberText, fontSize: 10.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
          if (order.ratedAt != null && order.ratedAt!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${'submitted_on'.tr} ${order.ratedAt!}',
              style: TextStyle(color: p.textSubtle, fontSize: 10.5),
            ),
          ],
        ],
      ),
    );
  }

  // 6. Maintenance Depot Location Card
  Widget _buildDepotCard(TechPalette p, WorkOrderModel order) {
    final fullAddr = order.fullDepotAddress;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_rounded, color: p.amberText, size: 18),
              const SizedBox(width: 8),
              Text(
                'maintenance_depot'.tr.toUpperCase(),
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          _buildInfoRow(
            p: p,
            label: 'depot_name'.tr,
            value: order.depotName.isNotEmpty ? order.depotName : 'main_transit_yard'.tr,
            isHighlight: true,
          ),
          if (fullAddr.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'full_address_label'.tr,
              value: fullAddr,
            ),
          ],
          if (order.hasDepotCoordinates) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'coordinates_label'.tr,
              value: '${order.depotLatitude!.toStringAsFixed(6)}, ${order.depotLongitude!.toStringAsFixed(6)}',
            ),
          ],
          if (order.eta != null && order.eta!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'eta_label'.tr,
              value: order.eta!,
              isHighlight: true,
            ),
          ],
          if (order.maintenanceBay != null && order.maintenanceBay!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              p: p,
              label: 'maintenance_bay'.tr,
              value: order.maintenanceBay!,
            ),
          ],
          if (order.hasDepotCoordinates) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                ApiConstants.buildGoogleStaticMapUrl(
                  lat: order.depotLatitude,
                  lng: order.depotLongitude,
                  zoom: 15,
                  width: 600,
                  height: 240,
                ),
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: controller.openDepotInMaps,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.map_outlined, size: 16),
              label: Text(
                'open_in_maps'.tr,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasOperationsContacts(WorkOrderModel order) {
    return (order.depotOperatorName?.isNotEmpty == true) ||
        (order.depotContactPerson?.isNotEmpty == true) ||
        (order.fleetContactPerson?.isNotEmpty == true) ||
        (order.depotEmergencyPhone?.isNotEmpty == true);
  }

  Widget _buildOperationsContactsCard(TechPalette p, WorkOrderModel order) {
    final opName = order.depotOperatorName ?? order.depotContactPerson;
    final opPhone = order.depotOperatorPhone ?? order.depotContactPhone;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.contact_phone_outlined, color: p.indigoText, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'operations_contacts'.tr.toUpperCase(),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'operator_and_fleet_contact'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (opName != null && opName.isNotEmpty) ...[
            _buildContactBlock(
              p: p,
              title: 'depot_operator_label'.tr,
              name: opName,
              phone: opPhone,
            ),
            const SizedBox(height: 8),
          ],
          if (order.fleetContactPerson != null && order.fleetContactPerson!.isNotEmpty) ...[
            _buildContactBlock(
              p: p,
              title: 'fleet_contact_label'.tr,
              name: order.fleetDesignation != null && order.fleetDesignation!.isNotEmpty
                  ? '${order.fleetContactPerson!} - ${order.fleetDesignation!}'
                  : order.fleetContactPerson!,
              phone: order.fleetPhone,
              email: order.fleetEmail,
            ),
            const SizedBox(height: 8),
          ],
          if (order.depotEmergencyPhone != null && order.depotEmergencyPhone!.isNotEmpty)
            InkWell(
              onTap: () => controller.callPhone(order.depotEmergencyPhone!),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: p.redPillBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.red.withValues(alpha: 0.35)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'depot_emergency_label'.tr,
                      style: TextStyle(color: p.redText, fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      order.depotEmergencyPhone!,
                      style: TextStyle(color: p.redText, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRequesterContactCard(TechPalette p, WorkOrderModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.phone_in_talk_rounded, color: p.purpleText, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'depot_contact_label'.tr.toUpperCase(),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'requester_onsite_label'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildContactBlock(
            p: p,
            title: 'name'.tr,
            name: order.requestedByName ?? '—',
            phone: order.requestedByPhone,
            email: order.requestedByEmail,
          ),
        ],
      ),
    );
  }

  Widget _buildContactBlock({
    required TechPalette p,
    required String title,
    required String name,
    String? phone,
    String? email,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: p.textMuted, fontSize: 10.5)),
          const SizedBox(height: 3),
          Text(
            name,
            style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
          ),
          if (phone != null && phone.trim().isNotEmpty) ...[
            const SizedBox(height: 5),
            InkWell(
              onTap: () => controller.callPhone(phone),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.phone_rounded, size: 13, color: p.cyanText),
                  const SizedBox(width: 5),
                  Text(
                    phone,
                    style: TextStyle(color: p.cyanText, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
          if (email != null && email.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            InkWell(
              onTap: () => controller.sendEmail(email),
              child: Text(
                email,
                style: TextStyle(color: p.textBody, fontSize: 11.5, fontFamily: 'monospace'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // 7. Activity Logs & Audit History
  Widget _buildAuditTrailCard(TechPalette p, WorkOrderModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_rounded, color: p.indigoText, size: 18),
              const SizedBox(width: 8),
              Text(
                'audit_trail'.tr.toUpperCase(),
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (order.timeline.isNotEmpty)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: order.timeline.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, idx) {
                final entry = order.timeline[idx];
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.inputBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: p.indigoText,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.title,
                              style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                            if (entry.description.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                entry.description,
                                style: TextStyle(color: p.textSecondary, fontSize: 10.5),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Text(
                        entry.timestamp,
                        style: TextStyle(color: p.textSubtle, fontSize: 9.5),
                      ),
                    ],
                  ),
                );
              },
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'initial_dispatch_logged'.tr,
                style: TextStyle(color: p.textSubtle, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }

  // 8. Sticky Bottom Action Bar
  Widget _buildBottomActionBar(TechPalette p, WorkOrderModel order, bool isDispatched, bool isOnSite, bool isResolved) {
    if (!isDispatched && !isOnSite && !isResolved) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.navBg,
        border: Border(top: BorderSide(color: p.cardBorder, width: 1.2)),
      ),
      child: isDispatched
          ? SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: controller.isSubmitting.value ? null : controller.markOnSite,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                icon: const Icon(Icons.pin_drop_rounded, size: 18),
                label: Text(
                  'mark_arrived'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            )
          : isOnSite
              ? InkWell(
                  onTap: () {
                    WorkOrderResolutionSheet.show(
                      Get.context!,
                      order,
                      onResolved: () => controller.fetchDetail(order.id),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.gradientPink.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_outline_rounded, size: 18, color: Colors.white),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'resolve_job'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: p.greenPillBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.green.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_rounded, size: 16, color: p.greenText),
                      const SizedBox(width: 6),
                      Text(
                        'completed_tested'.tr,
                        style: TextStyle(color: p.greenText, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      if (order.status.toLowerCase() == 'closed') ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.fieldBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'archived_by_depot'.tr,
                            style: TextStyle(color: p.textSecondary, fontSize: 10),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoRow({required TechPalette p, required String label, required String value, bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: p.textMuted, fontSize: 11)),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                color: isHighlight ? p.textPrimary : p.textBody,
                fontSize: 12,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgencyPill(TechPalette p, String urgency) {
    Color bg;
    Color text;
    String label = urgency.toUpperCase();
    switch (urgency.toLowerCase()) {
      case 'critical':
        bg = p.redPillBg;
        text = p.redText;
        label = 'critical'.tr.toUpperCase();
        break;
      case 'high':
        bg = p.amberPillBg;
        text = p.amberText;
        label = 'high'.tr.toUpperCase();
        break;
      case 'low':
        bg = const Color(0xFF64748B).withValues(alpha: 0.18);
        text = p.textSecondary;
        label = 'low'.tr.toUpperCase();
        break;
      default:
        bg = p.cyanPillBg;
        text = p.cyanText;
        label = 'normal'.tr.toUpperCase();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(
        label,
        style: TextStyle(color: text, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusPill(TechPalette p, String status) {
    Color bg;
    Color dot;
    String label = status;
    switch (status.toLowerCase()) {
      case 'resolved':
      case 'completed':
        bg = p.greenPillBg;
        dot = p.greenText;
        label = 'resolved'.tr;
        break;
      case 'closed':
        bg = const Color(0xFF64748B).withValues(alpha: 0.18);
        dot = p.textSecondary;
        label = 'closed'.tr;
        break;
      case 'rejected':
        bg = p.redPillBg;
        dot = p.redText;
        label = 'rejected'.tr;
        break;
      case 'approved':
        bg = p.purplePillBg;
        dot = p.purpleText;
        label = 'approved'.tr;
        break;
      case 'submitted':
        bg = p.amberPillBg;
        dot = p.amberText;
        label = 'pending'.tr;
        break;
      case 'on_site':
      case 'in_progress':
        bg = p.amberPillBg;
        dot = p.amberText;
        label = 'on_site'.tr;
        break;
      default:
        bg = p.indigoPillBg;
        dot = p.indigoText;
        label = 'dispatched'.tr;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(color: dot, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatTime(String dateTimeStr) {
    final dt = DateTime.tryParse(dateTimeStr);
    if (dt == null) return dateTimeStr;
    return TechnicianL10n.formatClock12(dt.toLocal(), padHour: true);
  }
}
