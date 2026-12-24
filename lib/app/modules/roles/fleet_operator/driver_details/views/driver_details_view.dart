import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../../../../../data/constants/api_constants.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../widgets/custom_button.dart';
import '../../utils/fleet_l10n_helper.dart';
import '../controllers/driver_details_controller.dart';

class DriverDetailsView extends GetView<DriverDetailsController> {
  const DriverDetailsView({super.key});

  String _formatDateOnly(String raw) {
    if (raw.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw.split('T').first;
    final l = dt.toLocal();
    return '${l.day.toString().padLeft(2, '0')}/${l.month.toString().padLeft(2, '0')}/${l.year}';
  }

  String _formatDateTime(String raw) {
    if (raw.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw;
    final l = dt.toLocal();
    final hh = l.hour.toString().padLeft(2, '0');
    final mm = l.minute.toString().padLeft(2, '0');
    return '${l.day.toString().padLeft(2, '0')}/${l.month.toString().padLeft(2, '0')}/${l.year}, $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          if (!controller.canView) {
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
                      Icon(Icons.lock_outline_rounded, color: p.rose, size: 42),
                      const SizedBox(height: 12),
                      Text(
                        'access_restricted_title'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 17, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'drivers_permission_revoked_msg'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 12.5),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: 'back_to_drivers'.tr,
                        onTap: () => Get.back(),
                        width: 170,
                        height: 42,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final d = controller.driver.value;
          if (controller.isLoading.value && d == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: AppTheme.gradientBlue),
                    const SizedBox(height: 12),
                    Text(
                      'loading_driver_details'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          if (d == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off_outlined, color: p.textMuted, size: 64),
                  const SizedBox(height: 16),
                  Text('driver_not_found_roster'.tr, style: TextStyle(color: p.textBody, fontSize: 15)),
                  const SizedBox(height: 20),
                  CustomButton(
                    text: 'back_to_roster'.tr,
                    onTap: () => Get.back(),
                    width: 170,
                    height: 42,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Top Bar
              _buildTopBar(context, p, d),

              // Scrollable Content
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => controller.loadDriverDetails(controller.driverId),
                  color: AppTheme.gradientBlue,
                  backgroundColor: p.cardBg,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Header Profile Banner + KYC / Approval Badges + Admin Actions
                        _buildProfileCard(p, d),
                        const SizedBox(height: 14),

                        // 2. Rejection Notice Banner (with Reason & Reviewer)
                        if (d.isRejected) ...[
                          _buildRejectionBanner(p, d),
                          const SizedBox(height: 14),
                        ],

                        // 3. Pending Review Banner
                        if (controller.canApprove && d.isPendingApproval) ...[
                          _buildPendingApprovalBanner(p),
                          const SizedBox(height: 14),
                        ],

                        // 4. Top 4 Metric Cards (Depot Base, Assigned Bus, Active Shift, DL Validity)
                        _buildTopFourMetricsGrid(p, d),
                        const SizedBox(height: 16),

                        // 5. Personal Identification & Demographics (8 fields)
                        _buildPersonalIdentificationCard(p, d),
                        const SizedBox(height: 14),

                        // 6. Residential Address & Google Places Location
                        _buildAddressLocationCard(p, d),
                        const SizedBox(height: 14),

                        // 7. Emergency Contact Person
                        _buildEmergencyContactCard(p, d),
                        const SizedBox(height: 14),

                        // 8. Commercial Driving License & Regulatory Compliance
                        _buildLicenseComplianceCard(p, d),
                        const SizedBox(height: 14),

                        // 9. Operations & Notes (Joining Date, Completed Trips, Roster Status, Notes)
                        _buildOperationsNotesCard(p, d),
                        const SizedBox(height: 14),

                        // 10. Driver Compliance & Legal Verification Attachments
                        _buildDocumentsCard(p, d),
                        const SizedBox(height: 14),

                        // 11. Audit Trail & Record Information
                        _buildAuditTrailCard(p, d),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
      bottomNavigationBar: Obx(() {
        final d = controller.driver.value;
        if (!controller.canView || d == null) return const SizedBox.shrink();
        return _buildBottomActions(p, d);
      }),
    );
  }

  Widget _buildTopBar(BuildContext context, FleetOpPalette p, DriverItemModel d) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(color: p.divider, width: 1.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                const CustomBackButton(),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        d.name,
                        style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${'badge_id_prefix'.tr}${d.displayBadgeId}',
                        style: TextStyle(color: p.textMuted, fontSize: 11, fontFamily: 'monospace'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.canUpdate)
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: p.iconPrimary, size: 22),
                  tooltip: 'edit_driver'.tr,
                  onPressed: controller.goToEditDriver,
                ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert_rounded, color: p.iconPrimary, size: 24),
                color: p.dialogBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (val) {
                  if (val == 'edit') {
                    controller.goToEditDriver();
                  } else if (val == 'active') {
                    controller.toggleDutyStatus('available');
                  } else if (val == 'off_duty') {
                    controller.toggleDutyStatus('off_duty');
                  } else if (val == 'verify') {
                    controller.verifyDriverDocs();
                  } else if (val == 'approve') {
                    controller.approveDriver();
                  } else if (val == 'reject') {
                    controller.openRejectDialog();
                  } else if (val == 'delete') {
                    controller.confirmDeleteDriver();
                  }
                },
                itemBuilder: (context) => [
                  if (controller.canUpdate)
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_note_rounded, color: p.lightBlue, size: 18),
                          const SizedBox(width: 10),
                          Text('edit_driver_profile'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13)),
                        ],
                      ),
                    ),
                  if (!d.isAvailable)
                    PopupMenuItem(
                      value: 'active',
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_outline_rounded, color: p.greenText, size: 18),
                          const SizedBox(width: 10),
                          Text('set_available_btn'.tr, style: TextStyle(color: p.greenText, fontSize: 13)),
                        ],
                      ),
                    ),
                  if (d.isAvailable || d.isOnDuty)
                    PopupMenuItem(
                      value: 'off_duty',
                      child: Row(
                        children: [
                          Icon(Icons.pause_circle_outline_rounded, color: p.textMuted, size: 18),
                          const SizedBox(width: 10),
                          Text('set_off_duty_btn'.tr, style: TextStyle(color: p.textSecondary, fontSize: 13)),
                        ],
                      ),
                    ),
                  if (controller.canApprove && !d.isVerified && !d.isRejected)
                    PopupMenuItem(
                      value: 'verify',
                      child: Row(
                        children: [
                          Icon(Icons.verified_outlined, color: p.teal, size: 18),
                          const SizedBox(width: 10),
                          Text('verify_driver_docs_btn'.tr, style: TextStyle(color: p.teal, fontSize: 13)),
                        ],
                      ),
                    ),
                  if (controller.canApprove && d.isVerified && (d.isPendingApproval || d.isRejected || !d.isAvailable))
                    PopupMenuItem(
                      value: 'approve',
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_outline_rounded, color: p.greenText, size: 18),
                          const SizedBox(width: 10),
                          Text('approve_driver_btn'.tr, style: TextStyle(color: p.greenText, fontSize: 13)),
                        ],
                      ),
                    ),
                  if (controller.canApprove && !d.isRejected && (d.isPendingApproval || !d.isVerified))
                    PopupMenuItem(
                      value: 'reject',
                      child: Row(
                        children: [
                          Icon(Icons.cancel_outlined, color: p.redText, size: 18),
                          const SizedBox(width: 10),
                          Text('reject_driver_btn'.tr, style: TextStyle(color: p.redText, fontSize: 13)),
                        ],
                      ),
                    ),
                  if (controller.canDelete) ...[
                    const PopupMenuDivider(height: 8),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, color: p.redText, size: 18),
                          const SizedBox(width: 10),
                          Text('delete_driver'.tr, style: TextStyle(color: p.redText, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(FleetOpPalette p, DriverItemModel d) {
    final avatarUrl = ApiConstants.resolveFileUrl(d.avatarUrl);
    final showVerifyBtn = controller.canApprove && !d.isVerified && !d.isRejected;
    final showApproveBtn =
        controller.canApprove && d.isVerified && (d.isPendingApproval || d.isRejected || !d.isAvailable);
    final showRejectBtn = controller.canApprove && !d.isRejected && (d.isPendingApproval || !d.isVerified);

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with gradient ring
              Container(
                width: 62,
                height: 62,
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.primaryGradient,
                ),
                child: Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: p.fieldBg),
                  clipBehavior: Clip.antiAlias,
                  child: avatarUrl.isNotEmpty
                      ? Image.network(
                          avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _buildAvatarFallback(p, d),
                        )
                      : _buildAvatarFallback(p, d),
                ),
              ),
              const SizedBox(width: 14),

              // Name, Verification / Approval Badges & Subtitle (Badge + Phone)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.name,
                      style: TextStyle(color: p.textPrimary, fontSize: 17, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (d.isRejected)
                          _buildStatusTag(
                            Icons.cancel_rounded,
                            'rejected'.tr,
                            p.redText,
                          )
                        else if (d.isVerified)
                          _buildStatusTag(
                            Icons.check_circle_rounded,
                            'docs_verified_caps'.tr,
                            p.greenText,
                          )
                        else
                          _buildStatusTag(
                            Icons.schedule_rounded,
                            'docs_pending_verification'.tr,
                            p.amberText,
                          ),
                        if (d.isPendingApproval)
                          _buildStatusTag(
                            Icons.hourglass_top_rounded,
                            'awaiting_approval_label'.tr,
                            p.amberText,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${'badge_short_label'.tr} ${d.displayBadgeId} · ${'phone_short_label'.tr} ${d.phone.isNotEmpty ? d.phone : '—'}',
                      style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontFamily: 'monospace'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Admin Verification / Approve / Reject Buttons (exact AdminDriverDetailsPage.jsx workflow)
          if (showVerifyBtn || showApproveBtn || showRejectBtn) ...[
            Divider(color: p.divider, height: 22),
            Obx(() {
              final busy = controller.isActionLoading.value;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (showVerifyBtn)
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: busy ? null : controller.verifyDriverDocs,
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (controller.isVerifying.value) ...[
                                  const SizedBox(
                                    width: 13,
                                    height: 13,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  ),
                                  const SizedBox(width: 6),
                                ] else ...[
                                  const Icon(Icons.verified_outlined, color: Colors.white, size: 15),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  'verify_driver_docs_btn'.tr,
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (showApproveBtn)
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: busy ? null : controller.approveDriver,
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (controller.isApproving.value) ...[
                                  const SizedBox(
                                    width: 13,
                                    height: 13,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  ),
                                  const SizedBox(width: 6),
                                ] else ...[
                                  const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 15),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  'approve_driver_btn'.tr,
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (showRejectBtn)
                    OutlinedButton.icon(
                      onPressed: busy ? null : controller.openRejectDialog,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.redText,
                        side: BorderSide(color: p.red),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 15),
                      label: Text(
                        'reject_driver_btn'.tr,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusTag(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.38)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            text.toUpperCase(),
            style: TextStyle(color: color, fontSize: 9.5, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarFallback(FleetOpPalette p, DriverItemModel d) {
    return Center(
      child: Text(
        d.name.isNotEmpty ? d.name[0].toUpperCase() : 'D',
        style: TextStyle(color: p.textPrimary, fontSize: 22, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildRejectionBanner(FleetOpPalette p, DriverItemModel d) {
    final reason = (d.rejectionReason?.trim().isNotEmpty == true)
        ? d.rejectionReason!.trim()
        : 'no_specific_rejection_reason'.tr;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.redPillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.red.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: p.red.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.close_rounded, color: p.redText, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'driver_registration_rejected'.tr,
                      style: TextStyle(color: p.redText, fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.red.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        'requires_reverification'.tr,
                        style: TextStyle(color: p.redText, fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (d.verifierName.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '${'reviewed_by_label'.tr} ${d.verifierName}',
              style: TextStyle(color: p.redText, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            'driver_rejected_desc'.tr,
            style: TextStyle(color: p.textBody, fontSize: 11.5),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.red.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'rejection_reason_heading'.tr,
                  style: TextStyle(color: p.redText, fontSize: 10, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 3),
                Text(
                  reason,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontFamily: 'monospace'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingApprovalBanner(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.amberPillBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.amber.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.schedule_rounded, color: p.amberText, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'awaiting_approval_label'.tr,
                  style: TextStyle(color: p.amberText, fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 3),
                Text(
                  'driver_awaiting_approval_desc'.tr,
                  style: TextStyle(color: p.textBody, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Exact Admin Panel Top 4 Metric Cards:
  /// 1. Assigned Depot Base | 2. Assigned Bus | 3. Active Shift | 4. DL Validity Status
  Widget _buildTopFourMetricsGrid(FleetOpPalette p, DriverItemModel d) {
    final busValue = (d.assignedVehicleReg != null && d.assignedVehicleReg!.trim().isNotEmpty)
        ? d.assignedVehicleReg!
        : (d.assignedBusId != null && d.assignedBusId!.trim().isNotEmpty
            ? 'bus_numbered'.trParams({'id': '${d.assignedBusId}'})
            : 'unassigned'.tr);
    final shiftValue = d.activeShift.isNotEmpty ? d.activeShift : 'general_shift'.tr;
    final dlStatusValue = (d.dlStatus.isNotEmpty ? d.dlStatus : 'valid').toUpperCase();
    final dlExpiryValue = d.dlExpiry.isNotEmpty ? d.dlExpiry : '—';

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildMetricCard(
                  p,
                  title: 'assigned_depot_base'.tr,
                  value: d.displayDepot,
                  subtitle: 'home_operating_terminal'.tr,
                  valueColor: p.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricCard(
                  p,
                  title: 'assigned_bus_kpi'.tr,
                  value: busValue,
                  subtitle: 'current_designated_vehicle'.tr,
                  titleColor: p.blueText,
                  valueColor: p.blueSoftText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildMetricCard(
                  p,
                  title: 'active_shift_kpi'.tr,
                  value: shiftValue,
                  subtitle: 'scheduled_duty_timing'.tr,
                  titleColor: p.greenText,
                  valueColor: p.greenText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricCard(
                  p,
                  title: 'dl_validity_status_kpi'.tr,
                  value: dlStatusValue,
                  subtitle: '${'expiry_prefix'.tr} $dlExpiryValue',
                  titleColor: p.amberText,
                  valueColor: p.amberText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    FleetOpPalette p, {
    required String title,
    required String value,
    required String subtitle,
    Color? titleColor,
    required Color valueColor,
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
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: titleColor ?? p.textMuted,
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(color: valueColor, fontSize: 13.5, fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(color: p.textSecondary, fontSize: 10.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Section: Personal Identification & Demographics (Admin Panel L458-503)
  Widget _buildPersonalIdentificationCard(FleetOpPalette p, DriverItemModel d) {
    return _buildSectionCard(
      p,
      icon: Icons.person_outline_rounded,
      title: 'personal_identification_demographics'.tr,
      child: Column(
        children: [
          _buildTwoColGrid(p, [
            _InfoCell('staff_employee_id'.tr, d.empId.isNotEmpty ? d.empId : '—', isMono: true),
            _InfoCell('depot_badge_id'.tr, d.displayBadgeId, isMono: true),
            _InfoCell('contact_phone_label'.tr, d.phone.isNotEmpty ? d.phone : '—'),
            _InfoCell('login_email_label'.tr, d.email.isNotEmpty ? d.email : '—'),
            _InfoCell('dob_label'.tr, d.dob.isNotEmpty ? d.dob : '—'),
            _InfoCell('gender_label'.tr, d.gender.isNotEmpty ? d.gender : '—'),
            _InfoCell(
              'blood_group_label'.tr,
              d.bloodGroup.isNotEmpty ? d.bloodGroup : '—',
              valueColor: d.bloodGroup.isNotEmpty ? p.redText : p.textPrimary,
            ),
            _InfoCell('experience_service_label'.tr, d.experienceYears.isNotEmpty ? d.experienceYears : '—'),
          ]),
        ],
      ),
    );
  }

  /// Section: Residential Address & Google Places Location (Admin Panel L505-563)
  Widget _buildAddressLocationCard(FleetOpPalette p, DriverItemModel d) {
    final pinCountry = '${d.pincode.isNotEmpty ? '${d.pincode}, ' : ''}${d.country.isNotEmpty ? d.country : 'india_country'.tr}';
    final hasGeo = d.latitude != null || d.longitude != null || d.placeId.isNotEmpty;

    return _buildSectionCard(
      p,
      icon: Icons.location_on_outlined,
      title: 'residential_google_places_title'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'full_residential_address'.tr.toUpperCase(),
            style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.cardBorder),
            ),
            child: Text(
              d.address.isNotEmpty ? d.address : '—',
              style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 12),
          _buildTwoColGrid(p, [
            _InfoCell('city_district_label'.tr, d.city.isNotEmpty ? d.city : '—'),
            _InfoCell('state_label'.tr, d.state.isNotEmpty ? d.state : '—'),
            _InfoCell('pincode_country_label'.tr, pinCountry),
          ]),
          if (hasGeo) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.greenPillBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.green.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'google_geolocation_label'.tr,
                    style: TextStyle(color: p.greenText, fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                  if (d.placeId.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      '${'place_id_label'.tr} ${d.placeId}',
                      style: TextStyle(color: p.greenText, fontSize: 11, fontFamily: 'monospace'),
                    ),
                  ],
                  if (d.latitude != null && d.longitude != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${'lat_label'.tr}: ${d.latitude}, ${'lng_label'.tr}: ${d.longitude}',
                            style: TextStyle(color: p.textPrimary, fontSize: 11, fontFamily: 'monospace', fontWeight: FontWeight.w600),
                          ),
                        ),
                        InkWell(
                          onTap: () => controller.openGoogleMaps(d.latitude!, d.longitude!),
                          child: ShaderMask(
                            shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                            child: Text(
                              'open_in_google_maps'.tr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Section: Emergency Contact Person (Admin Panel L565-594)
  Widget _buildEmergencyContactCard(FleetOpPalette p, DriverItemModel d) {
    return _buildSectionCard(
      p,
      icon: Icons.warning_amber_rounded,
      title: 'emergency_contact_person_title'.tr,
      child: _buildTwoColGrid(p, [
        _InfoCell('contact_person_label'.tr, d.emergencyContactName.isNotEmpty ? d.emergencyContactName : '—'),
        _InfoCell('relationship_label'.tr, d.emergencyContactRelation.isNotEmpty ? d.emergencyContactRelation : '—'),
        _InfoCell(
          'emergency_phone_label'.tr,
          d.emergencyContact.isNotEmpty ? d.emergencyContact : '—',
          valueColor: d.emergencyContact.isNotEmpty ? p.redText : p.textPrimary,
        ),
      ]),
    );
  }

  /// Section: Commercial Driving License & Regulatory Compliance (Admin Panel L596-667)
  Widget _buildLicenseComplianceCard(FleetOpPalette p, DriverItemModel d) {
    return _buildSectionCard(
      p,
      icon: Icons.description_outlined,
      title: 'commercial_dl_kyc_title'.tr,
      child: Column(
        children: [
          _buildTwoColGrid(p, [
            _InfoCell('dl_number_label'.tr, d.licenseNumber.isNotEmpty ? d.licenseNumber : '—', isMono: true),
            _InfoCell('license_type_label'.tr, d.licenseType.isNotEmpty ? FleetL10n.licenseTypeLabel(d.licenseType) : '—'),
            _InfoCell('issue_date_label'.tr, d.issueDate.isNotEmpty ? d.issueDate : '—'),
            _InfoCell('dl_expiry_label'.tr, d.dlExpiry.isNotEmpty ? d.dlExpiry : '—'),
            _InfoCell('rto_authority_label'.tr, d.issuingAuthority.isNotEmpty ? d.issuingAuthority : '—'),
            _InfoCell('medical_validity_label'.tr, d.medicalFitnessValidUntil.isNotEmpty ? d.medicalFitnessValidUntil : '—'),
          ]),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'aadhaar_kyc_label'.tr.toUpperCase(),
                      style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    if (d.isRejected)
                      _buildStatusTag(Icons.close_rounded, 'rejected'.tr, p.redText)
                    else if (d.isVerified)
                      _buildStatusTag(Icons.check_rounded, 'aadhaar_verified_label'.tr, p.greenText)
                    else
                      _buildStatusTag(Icons.schedule_rounded, 'unverified_label'.tr, p.amberText),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'docs_verified_label'.tr.toUpperCase(),
                      style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    if (d.isRejected)
                      _buildStatusTag(Icons.close_rounded, 'rejected'.tr, p.redText)
                    else if (d.documentsVerified)
                      _buildStatusTag(Icons.check_rounded, 'verified_label'.tr, p.greenText)
                    else
                      _buildStatusTag(Icons.schedule_rounded, 'pending_review'.tr, p.amberText),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Section: Operations & Notes (Admin Panel L669-700)
  Widget _buildOperationsNotesCard(FleetOpPalette p, DriverItemModel d) {
    return _buildSectionCard(
      p,
      icon: Icons.edit_note_rounded,
      title: 'operations_notes_title'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTwoColGrid(p, [
            _InfoCell('date_of_joining_label'.tr, _formatDateOnly(d.joiningDate)),
            _InfoCell('total_completed_trips'.tr, '${d.totalTrips} ${'trips_unit'.tr}'),
            _InfoCell('roster_status_label'.tr, (d.status.isNotEmpty ? d.status : 'available').toUpperCase()),
          ]),
          if (d.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'operational_notes_heading'.tr.toUpperCase(),
                    style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    d.notes,
                    style: TextStyle(color: p.textBody, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Section: Driver Compliance & Legal Verification Attachments (Admin Panel L701-712)
  Widget _buildDocumentsCard(FleetOpPalette p, DriverItemModel d) {
    final docs = d.documents;

    return _buildSectionCard(
      p,
      icon: Icons.folder_shared_outlined,
      title: '${'driver_compliance_attachments'.tr} (${docs.length})',
      child: docs.isEmpty
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline_rounded, color: p.textMuted, size: 16),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'no_docs_uploaded'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: docs.map((doc) {
                final bool isDocVerified = !d.isRejected && (doc.verified || d.isVerified);
                final Color badgeColor = d.isRejected
                    ? p.redText
                    : (isDocVerified ? p.greenText : p.amberText);
                final String badgeText = d.isRejected
                    ? 'rejected'.tr
                    : (isDocVerified ? 'verified_label'.tr : 'pending_review'.tr);

                final metaParts = <String>[
                  doc.category,
                  if (doc.formattedSize?.isNotEmpty == true) doc.formattedSize!,
                  if (doc.hasServerUploadDate && doc.uploadedAt.isNotEmpty) _formatDateOnly(doc.uploadedAt),
                ];

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(Icons.description_outlined, color: Colors.white, size: 17),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doc.name,
                                  style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  metaParts.join(' · '),
                                  style: TextStyle(color: p.textMuted, fontSize: 10.5),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
                            ),
                            child: Text(
                              badgeText.toUpperCase(),
                              style: TextStyle(color: badgeColor, fontSize: 9.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      if (doc.url.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _showDocDialog(p, doc),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 7),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.remove_red_eye_outlined, color: Colors.white, size: 14),
                                    const SizedBox(width: 5),
                                    Text(
                                      'view_document_btn'.tr,
                                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  void _showDocDialog(FleetOpPalette p, FleetDocumentModel doc) {
    final fullUrl = ApiConstants.resolveFileUrl(doc.url);
    Get.dialog(
      Dialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      doc.name,
                      style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: p.iconMuted, size: 20),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  fullUrl,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.insert_drive_file_outlined, color: p.textMuted, size: 48),
                        const SizedBox(height: 8),
                        Text(
                          'document_preview_unavailable'.tr,
                          style: TextStyle(color: p.textSecondary, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => controller.openDocumentUrl(doc.url),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: p.blueText,
                    side: BorderSide(color: p.blue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: Text('view_full'.tr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Section: Audit Trail & Record Information (Admin Panel L714-747)
  Widget _buildAuditTrailCard(FleetOpPalette p, DriverItemModel d) {
    final createdByText = d.creatorName.isNotEmpty
        ? d.creatorName
        : (d.createdById.isNotEmpty ? 'user_numbered'.trParams({'id': d.createdById}) : 'system_admin_label'.tr);
    final updatedByText = d.updaterName.isNotEmpty
        ? d.updaterName
        : (d.updatedById.isNotEmpty ? 'user_numbered'.trParams({'id': d.updatedById}) : '—');

    return _buildSectionCard(
      p,
      icon: Icons.history_edu_rounded,
      title: 'audit_trail_title'.tr,
      child: _buildTwoColGrid(p, [
        _InfoCell('created_by_label'.tr, createdByText),
        _InfoCell('created_at_label'.tr, _formatDateTime(d.createdAt)),
        _InfoCell('last_updated_by'.tr, updatedByText),
        _InfoCell('last_updated_at'.tr, _formatDateTime(d.updatedAt)),
      ]),
    );
  }

  Widget _buildSectionCard(
    FleetOpPalette p, {
    required IconData icon,
    required String title,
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
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 15),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Divider(color: p.divider, height: 22),
          child,
        ],
      ),
    );
  }

  Widget _buildTwoColGrid(FleetOpPalette p, List<_InfoCell> cells) {
    final rows = <Widget>[];
    for (int i = 0; i < cells.length; i += 2) {
      final left = cells[i];
      final right = (i + 1 < cells.length) ? cells[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildInfoBox(p, left)),
              const SizedBox(width: 10),
              Expanded(
                child: right != null ? _buildInfoBox(p, right) : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < cells.length) {
        rows.add(const SizedBox(height: 10));
      }
    }
    return Column(children: rows);
  }

  Widget _buildInfoBox(FleetOpPalette p, _InfoCell cell) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            cell.label.toUpperCase(),
            style: TextStyle(color: p.textMuted, fontSize: 9, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            cell.value,
            style: TextStyle(
              color: cell.valueColor ?? p.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: cell.isMono ? 'monospace' : null,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(FleetOpPalette p, DriverItemModel d) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border(top: BorderSide(color: p.divider, width: 1.2)),
      ),
      child: Row(
        children: [
          if (controller.canUpdate) ...[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: controller.goToEditDriver,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: p.lightBlue),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: Icon(Icons.edit_outlined, size: 16, color: p.lightBlue),
                label: Text(
                  'edit_driver'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.lightBlue, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: d.isAvailable ? null : AppTheme.primaryGradient,
                color: d.isAvailable ? p.btnMutedBg : null,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    final newStatus = d.isAvailable ? 'off_duty' : 'available';
                    controller.toggleDutyStatus(newStatus);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          d.isAvailable ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            d.isAvailable ? 'set_off_duty_btn'.tr : 'set_available_btn'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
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
    );
  }
}

class _InfoCell {
  final String label;
  final String value;
  final bool isMono;
  final Color? valueColor;

  const _InfoCell(
    this.label,
    this.value, {
    this.isMono = false,
    this.valueColor,
  });
}
