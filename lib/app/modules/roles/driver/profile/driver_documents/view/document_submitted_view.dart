import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/driver_documents/view/upload_doc_stepper.dart' show UploadDocStepper;
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_l10n.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controller/upload_document_controller.dart';

class DocumentSubmittedView extends GetView<UploadDocumentController> {
  const DocumentSubmittedView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        controller.onGoToDocumentsRoster();
      },
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  children: [
                    _buildHeader(p),
                    const SizedBox(height: 18),
                    UploadDocStepper(currentStep: 4, stepLabels: controller.stepLabels),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  children: [
                    _buildSuccessBadge(p),
                    const SizedBox(height: 16),
                    Text(
                      'doc_uploaded_success'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'doc_received_queued'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 18),
                    _buildDetailsCard(p),
                    const SizedBox(height: 16),
                    _buildWhatsNextBanner(p),
                  ],
                ),
              ),
              _buildFooterButtons(p),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(DriverPalette p) {
    return Row(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: controller.onGoToDocumentsRoster,
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Icon(Icons.arrow_back, color: p.iconPrimary),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text('document_status'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 17.5, fontWeight: FontWeight.w700)),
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

  // ---------------- Success badge (green ring + check + decorative dots) ----------------
  Widget _buildSuccessBadge(DriverPalette p) {
    return SizedBox(
      width: 130,
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ..._buildDots(),
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: p.green, width: 2.5),
              boxShadow: [BoxShadow(color: p.green.withValues(alpha: 0.25), blurRadius: 24, spreadRadius: 2)],
            ),
            child: Icon(Icons.check, color: p.green, size: 40),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDots() {
    const positions = [
      Alignment(-0.8, -0.7),
      Alignment(0.9, -0.5),
      Alignment(-0.95, 0.2),
      Alignment(0.8, 0.75),
      Alignment(-0.3, 0.95),
      Alignment(0.25, -0.98),
    ];
    return positions
        .map(
          (a) => Align(
            alignment: a,
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(color: AppTheme.gradientPink, shape: BoxShape.circle),
            ),
          ),
        )
        .toList();
  }

  // ---------------- Details card ----------------
  Widget _buildDetailsCard(DriverPalette p) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: p.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.border), boxShadow: p.cardShadows),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(controller.documentIcon, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    DriverL10n.localizeDocTitle(controller.documentTypeKey, controller.documentTitle),
                    style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
                Obx(
                  () => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(color: p.amberPillBg, borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.access_time, color: p.amberText, size: 11),
                        const SizedBox(width: 4),
                        Text(
                          DriverL10n.localizeLabel(controller.reviewStatusLabel.value),
                          style: TextStyle(color: p.amberText, fontSize: 10.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _divider(p),
          Obx(() => _detailRow(p, Icons.event_available_outlined, 'submitted_on'.tr, controller.submittedOnText)),
          _divider(p),
          Obx(() => _detailRow(p, Icons.description_outlined, 'attached_file'.tr, controller.fileName.value.isNotEmpty ? controller.fileName.value : 'drv_doc_fallback'.tr)),
          _divider(p),
          Obx(() => _detailRow(p, Icons.sd_storage_outlined, 'file_size'.tr, controller.fileSizeText.value.isNotEmpty ? DriverL10n.localizeLabel(controller.fileSizeText.value) : 'drv_doc_attached_size'.tr)),
          _divider(p),
          Obx(() => _detailRow(p, Icons.access_time, 'expected_review_time_label'.tr, DriverL10n.localizeLabel(controller.expectedReviewTime.value), isLast: true)),
        ],
      ),
    );
  }

  Widget _divider(DriverPalette p) => Divider(color: p.divider, height: 1);

  Widget _detailRow(DriverPalette p, IconData icon, String label, String value, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
            child: Icon(icon, color: Colors.white, size: 15),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- What happens next banner ----------------
  Widget _buildWhatsNextBanner(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.bluePillBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.blue.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: p.blueText, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('what_happens_next'.tr, style: TextStyle(color: p.blueText, fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  'compliance_verify_next_full'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Footer buttons ----------------
  Widget _buildFooterButtons(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(color: p.bg, border: Border(top: BorderSide(color: p.divider))),
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: controller.onGoToDocumentsRoster,
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.folder_shared_outlined, color: Colors.white, size: 17),
                  const SizedBox(width: 8),
                  Text('go_to_documents_roster'.tr, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: controller.onGoToDashboard,
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.home_outlined, color: p.textSecondary, size: 17),
                  const SizedBox(width: 8),
                  Text('go_to_dashboard'.tr, style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
