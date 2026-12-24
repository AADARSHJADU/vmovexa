import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/driver_documents/model/document_requirement_model.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_l10n.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controller/driver_documents_controller.dart';

class DriverDocumentsView extends GetView<DriverDocumentsController> {
  const DriverDocumentsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: _buildHeader(p),
            ),
            Expanded(
              child: Obx(
                () => controller.isLoading.value && controller.documents.isEmpty
                    ? const Center(child: CircularProgressIndicator(color: AppTheme.gradientBlue))
                    : RefreshIndicator(
                        color: AppTheme.gradientBlue,
                        backgroundColor: p.cardBg,
                        onRefresh: controller.onRefresh,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 4),

                            // Driver KYC & DL Summary Metric Cards (matching website)
                            _buildSummaryMetrics(p),

                            // Rejection Alert Banner if rejected
                            if (controller.isRejected.value) ...[
                              const SizedBox(height: 12),
                              _buildRejectionBanner(p),
                            ],

                            const SizedBox(height: 18),
                            _buildDocumentsHeader(p),
                            const SizedBox(height: 10),
                            _buildDocumentsList(),
                            const SizedBox(height: 14),
                            _buildFormatNote(p),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(DriverPalette p) {
    return Row(
      children: [
        GestureDetector(
          onTap: controller.onBackPressed,
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Icon(Icons.arrow_back, color: p.iconPrimary),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      'driver_documents'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusBadge(p),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'driver_docs_sub'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: controller.onInfoTap,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                  blurRadius: 4,
                ),
              ],
            ),
            child: const Icon(Icons.info_outline, color: Colors.white, size: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(DriverPalette p) {
    return Obx(() {
      if (controller.isRejected.value) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: p.redPillBg,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: p.red.withValues(alpha: 0.3)),
          ),
          child: Text('rejected'.tr.toUpperCase(), style: TextStyle(color: p.redText, fontSize: 8.5, fontWeight: FontWeight.bold)),
        );
      }
      if (controller.isVerified.value) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: p.greenPillBg,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: p.green.withValues(alpha: 0.3)),
          ),
          child: Text('verified'.tr.toUpperCase(), style: TextStyle(color: p.greenText, fontSize: 8.5, fontWeight: FontWeight.bold)),
        );
      }
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: p.amberPillBg,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: p.amber.withValues(alpha: 0.3)),
        ),
        child: Text('under_review'.tr.toUpperCase(), style: TextStyle(color: p.amberText, fontSize: 8.5, fontWeight: FontWeight.bold)),
      );
    });
  }

  // ---------------- Summary Metric Cards (DL No, Bus, Shift, Validity) ----------------
  Widget _buildSummaryMetrics(DriverPalette p) {
    return Obx(() {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _metricBox(
                    p: p,
                    label: 'dl_number'.tr,
                    value: controller.dlNumber.value,
                    subtext: 'commercial_heavy_dl'.tr,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _metricBox(
                    p: p,
                    label: 'assigned_bus'.tr,
                    value: DriverL10n.localizeLabel(controller.assignedBus.value),
                    subtext: 'active_vehicle'.tr,
                    color: p.cyanText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _metricBox(
                    p: p,
                    label: 'active_shift'.tr,
                    value: DriverL10n.localizeShiftType(controller.activeShift.value),
                    subtext: 'roster_duty'.tr,
                    color: p.greenText,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _metricBox(
                    p: p,
                    label: 'dl_validity'.tr,
                    value: DriverL10n.localizeLabel(controller.dlStatus.value),
                    subtext: 'exp_prefix'.trParams({'date': controller.dlExpiry.value}),
                    color: p.amberText,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _metricBox({
    required DriverPalette p,
    required String label,
    required String value,
    required String subtext,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: p.textSubtle, fontSize: 8.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(subtext, style: TextStyle(color: p.textSubtle, fontSize: 9.5), maxLines: 1),
        ],
      ),
    );
  }

  Widget _buildRejectionBanner(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.redPillBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, color: p.redText, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'doc_verification_rejected'.tr,
                  style: TextStyle(color: p.redText, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  controller.rejectionReason.value.isNotEmpty
                      ? controller.rejectionReason.value
                      : 'reupload_clear_docs'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsHeader(DriverPalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'compliance_legal_attachments'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 8),
        Obx(() {
          final uploadedCount = controller.documents.where((d) => d.status != DocumentReqStatus.notUploaded).length;
          final totalCount = controller.documents.length;
          return Text(
            '$uploadedCount / $totalCount ${'attached_fraction'.tr}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.w600),
          );
        }),
      ],
    );
  }

  Widget _buildDocumentsList() {
    return Obx(
      () {
        final canEdit = !controller.isVerified.value || controller.isRejected.value;
        return Column(
          children: controller.documents
              .map(
                (doc) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _DocumentCard(
                    document: doc,
                    isLocked: !canEdit,
                    onTap: () => controller.onDocumentTap(doc),
                    onDelete: canEdit && doc.status != DocumentReqStatus.notUploaded
                        ? () => controller.deleteDocument(doc.id)
                        : null,
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildFormatNote(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.gradientBlue.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShaderMask(
            shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
            child: const Icon(Icons.check_circle_outline, color: Colors.white, size: 15),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('supported_formats_note'.tr, style: TextStyle(color: p.textSecondary, fontSize: 11)),
                const SizedBox(height: 1),
                Text('file_size_note'.tr, style: TextStyle(color: p.textSubtle, fontSize: 10.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Document card with live attachment information
// =====================================================================
class _DocumentCard extends StatelessWidget {
  final DocumentRequirement document;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final bool isLocked;

  const _DocumentCard({
    required this.document,
    required this.onTap,
    this.onDelete,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    final isUploaded = document.status != DocumentReqStatus.notUploaded;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isUploaded
                ? document.status.color.withValues(alpha: 0.25)
                : p.border,
            width: 1.2,
          ),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Leading Icon Box
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: document.status.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(document.icon, color: document.status.color, size: 18),
                ),
                const SizedBox(width: 10),

                // Title, Category, and Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: RichText(
                              text: TextSpan(
                                text: DriverL10n.localizeDocTitle(document.docType, document.title),
                                style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
                                children: document.isMandatory
                                    ? [TextSpan(text: ' *', style: TextStyle(color: p.redText, fontWeight: FontWeight.bold))]
                                    : const [],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: p.subtleOverlay,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              document.isMandatory ? 'mandatory'.tr : 'optional'.tr,
                              style: TextStyle(color: p.textMuted, fontSize: 9, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        DriverL10n.localizeDocCategory(document.docType, document.category),
                        style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                      ),
                    ],
                  ),
                ),

                // Right Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: document.status.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: document.status.color.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(document.status.icon, color: document.status.color, size: 11),
                      const SizedBox(width: 4),
                      Text(
                        document.status.label,
                        style: TextStyle(
                          color: document.status.color,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // If Document is Uploaded, Show File Details Box (matches web)
            if (isUploaded) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.insert_drive_file_outlined, color: p.textMuted, size: 15),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            document.fileName?.isNotEmpty == true ? document.fileName! : 'attached_file'.tr,
                            style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            [
                              if (document.fileSize?.isNotEmpty == true) document.fileSize!,
                              if (document.validTillText != null) document.validTillText!,
                            ].join(' • '),
                            style: TextStyle(color: p.textSubtle, fontSize: 9.5),
                          ),
                        ],
                      ),
                    ),
                    // Action: View Preview
                    InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.cyan.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.visibility_outlined, color: p.cyanText, size: 12),
                            const SizedBox(width: 4),
                            Text('view_action'.tr, style: TextStyle(color: p.cyanText, fontSize: 10, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                    if (onDelete != null) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: onDelete,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: p.redPillBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(Icons.delete_outline_rounded, color: p.redText, size: 14),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ] else if (!isLocked) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.gradientBlue.withValues(alpha: 0.25),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.file_upload_outlined, color: Colors.white, size: 13),
                        const SizedBox(width: 4),
                        Text('${'upload_action'.tr} ${'document_status'.tr.split(' ')[0]}', style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
