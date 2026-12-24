import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/driver_documents/view/upload_doc_stepper.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_l10n.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controller/upload_document_controller.dart';

class PreviewDocumentView extends GetView<UploadDocumentController> {
  const PreviewDocumentView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  _buildHeader(p),
                  Obx(() {
                    final isExisting = controller.remoteUrl.value.isNotEmpty && controller.filePath.value.isEmpty;
                    if (isExisting) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      children: [
                        const SizedBox(height: 14),
                        UploadDocStepper(currentStep: controller.currentStep.value, stepLabels: controller.stepLabels),
                      ],
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Obx(() {
                    final isExisting = controller.remoteUrl.value.isNotEmpty && controller.filePath.value.isEmpty;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isExisting ? 'doc_details_verification'.tr : 'preview_document'.tr,
                          style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isExisting
                              ? 'review_doc_clearance_sub'.tr
                              : 'verify_doc_before_submit_sub'.tr,
                          style: TextStyle(color: p.textMuted, fontSize: 11.5),
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 14),
                  _buildPreviewCard(context, p),
                  const SizedBox(height: 18),
                  Text('file_information'.tr, style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  _buildFileInfoCard(p),
                  const SizedBox(height: 16),
                  _buildTipsCard(p),
                ],
              ),
            ),
            _buildFooterButtons(p),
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
          child: Obx(() {
            final isExisting = controller.remoteUrl.value.isNotEmpty && controller.filePath.value.isEmpty;
            return Text(
              isExisting ? 'document_details'.tr : 'upload_document'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textPrimary, fontSize: 17.5, fontWeight: FontWeight.w700),
            );
          }),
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

  // ---------------- Document preview card ----------------
  Widget _buildPreviewCard(BuildContext context, DriverPalette p) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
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
                  child: Text(controller.documentTitle, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w700)),
                ),
                Obx(
                  () {
                    final isExisting = controller.remoteUrl.value.isNotEmpty && controller.filePath.value.isEmpty;
                    final stat = controller.documentStatus.value;
                    Color badgeColor = p.greenText;
                    Color badgeBg = p.greenPillBg;
                    String badgeText = controller.previewQualityLabel.value;
                    IconData badgeIcon = Icons.check;

                    if (isExisting) {
                      final s = stat.toLowerCase();
                      if (controller.isReadOnly || s.contains('verified')) {
                        badgeColor = p.greenText;
                        badgeBg = p.greenPillBg;
                        badgeText = 'verified'.tr.toUpperCase();
                        badgeIcon = Icons.verified;
                      } else if (s.contains('rejected')) {
                        badgeColor = p.redText;
                        badgeBg = p.redPillBg;
                        badgeText = 'rejected'.tr.toUpperCase();
                        badgeIcon = Icons.cancel;
                      } else {
                        badgeColor = p.amberText;
                        badgeBg = p.amberPillBg;
                        badgeText = 'under_review'.tr.toUpperCase();
                        badgeIcon = Icons.access_time;
                      }
                    }

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(badgeText, style: TextStyle(color: badgeColor, fontSize: 10.5, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 4),
                          Icon(badgeIcon, color: badgeColor, size: 12),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          // Document image preview
          Obx(
            () {
              final isLocal = controller.filePath.value.isNotEmpty && File(controller.filePath.value).existsSync();
              final isRemote = controller.remoteUrl.value.isNotEmpty;
              final fullRemoteUrl = isRemote ? ApiConstants.resolveFileUrl(controller.remoteUrl.value) : '';
              final ext = controller.fileType.value.toLowerCase();
              final lowerName = controller.fileName.value.toLowerCase();
              final lowerRemote = fullRemoteUrl.toLowerCase();
              final isPdf = ext == 'pdf' || lowerRemote.endsWith('.pdf') || lowerName.endsWith('.pdf');
              final isDocFile = ext == 'doc' ||
                  ext == 'docx' ||
                  lowerRemote.endsWith('.doc') ||
                  lowerRemote.endsWith('.docx') ||
                  lowerName.endsWith('.doc') ||
                  lowerName.endsWith('.docx');
              final isNonImageDoc = isPdf || isDocFile;

              Widget buildNonImageCard() {
                final badgeColor = isPdf ? p.redText : p.cyanText;
                final icon = isPdf ? Icons.picture_as_pdf_outlined : Icons.description_outlined;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: badgeColor, size: 36),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        controller.fileName.value.isNotEmpty ? controller.fileName.value : 'attached_file'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isLocal ? 'ready_to_submit'.tr : 'pdf_stored_securely'.tr,
                      style: TextStyle(color: p.textSubtle, fontSize: 10),
                    ),
                  ],
                );
              }

              return Container(
                height: 200,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                ),
                alignment: Alignment.center,
                child: isLocal
                    ? (isNonImageDoc
                        ? buildNonImageCard()
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              File(controller.filePath.value),
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.contain,
                            ),
                          ))
                    : isRemote
                        ? (isNonImageDoc
                            ? buildNonImageCard()
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  fullRemoteUrl,
                                  width: double.infinity,
                                  height: 200,
                                  fit: BoxFit.contain,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return const Center(child: CircularProgressIndicator(color: AppTheme.gradientBlue, strokeWidth: 2));
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    return Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.insert_drive_file_outlined, color: p.textSubtle, size: 38),
                                        const SizedBox(height: 6),
                                        Text(
                                          controller.fileName.value.isNotEmpty ? controller.fileName.value : 'attached_file'.tr,
                                          style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'file_stored_on_server'.tr,
                                          style: TextStyle(
                                            color: p.textSubtle,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ))
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image_outlined, color: p.iconMuted, size: 38),
                              const SizedBox(height: 6),
                              Text('no_doc_image_selected'.tr, style: TextStyle(color: p.textSubtle, fontSize: 11)),
                            ],
                          ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: GestureDetector(
              onTap: () => _openFullscreen(context),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.borderStrong),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.fullscreen, color: p.textSecondary, size: 16),
                    const SizedBox(width: 6),
                    Text('view_fullscreen'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFullscreen(BuildContext context) async {
    final isLocal = controller.filePath.value.isNotEmpty && File(controller.filePath.value).existsSync();
    final isRemote = controller.remoteUrl.value.isNotEmpty;
    if (!isLocal && !isRemote) return;

    final fullRemoteUrl = isRemote ? ApiConstants.resolveFileUrl(controller.remoteUrl.value) : '';
    final ext = controller.fileType.value.toLowerCase();
    final lowerName = controller.fileName.value.toLowerCase();
    final lowerRemote = fullRemoteUrl.toLowerCase();
    final isNonImageDoc = ext == 'pdf' ||
        ext == 'doc' ||
        ext == 'docx' ||
        lowerName.endsWith('.pdf') ||
        lowerName.endsWith('.doc') ||
        lowerName.endsWith('.docx') ||
        lowerRemote.endsWith('.pdf') ||
        lowerRemote.endsWith('.doc') ||
        lowerRemote.endsWith('.docx');

    if (isNonImageDoc) {
      if (isRemote && fullRemoteUrl.isNotEmpty) {
        final uri = Uri.tryParse(fullRemoteUrl);
        if (uri != null) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      } else {
        final p = DriverPalette.current;
        Get.snackbar(
          controller.fileName.value.isNotEmpty ? controller.fileName.value : 'document_details'.tr,
          'ready_to_submit'.tr,
          backgroundColor: p.cardBg,
          colorText: p.textPrimary,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return;
    }

    Get.dialog(
      Dialog(
        backgroundColor: Colors.black.withValues(alpha: 0.95),
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                panEnabled: true,
                minScale: 0.8,
                maxScale: 4.0,
                child: isLocal
                    ? Image.file(File(controller.filePath.value))
                    : Image.network(
                        fullRemoteUrl,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, color: Colors.white54, size: 60),
                      ),
              ),
            ),
            Positioned(
              top: 40,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- File info card ----------------
  Widget _buildFileInfoCard(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: p.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: p.border), boxShadow: p.cardShadows),
      child: Obx(
        () {
          final isUploadedOnServer = controller.remoteUrl.value.isNotEmpty;
          return Column(
            children: [
              _infoRow(p, Icons.description_outlined, 'file_name'.tr, controller.fileName.value.isNotEmpty ? controller.fileName.value : '—'),
              _divider(p),
              _infoRow(p, Icons.sd_storage_outlined, 'file_size'.tr, controller.fileSizeText.value.isNotEmpty ? DriverL10n.localizeLabel(controller.fileSizeText.value) : '—'),
              _divider(p),
              _infoRow(p, Icons.insert_drive_file_outlined, 'file_type'.tr, controller.fileType.value.isNotEmpty ? controller.fileType.value : 'IMAGE'),
              _divider(p),
              _infoRow(
                p,
                Icons.verified_outlined,
                'document_status'.tr,
                isUploadedOnServer ? _formatDocStatus(controller.documentStatus.value) : 'ready_to_submit'.tr,
                highlightStatus: true,
              ),
              _divider(p),
              _infoRow(p, Icons.access_time, 'uploaded_on'.tr, controller.uploadedOnText, isLast: true),
            ],
          );
        },
      ),
    );
  }

  Widget _infoRow(DriverPalette p, IconData icon, String label, String value, {bool isLast = false, bool highlightStatus = false}) {
    Color valColor = p.textPrimary;
    if (highlightStatus) {
      final rawStatus = controller.documentStatus.value.toLowerCase();
      final v = value.toLowerCase();
      if (rawStatus.contains('verified') || v.contains('verified') || v == 'verified'.tr.toLowerCase()) {
        valColor = p.greenText;
      } else if (rawStatus.contains('rejected') || v.contains('rejected') || v == 'rejected'.tr.toLowerCase()) {
        valColor = p.redText;
      } else {
        valColor = p.amberText;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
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
              style: TextStyle(color: valColor, fontSize: 12.5, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(DriverPalette p) => Divider(color: p.divider, height: 1);

  Widget _buildTipsCard(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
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
            child: const Icon(Icons.info_outline, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('tips'.tr, style: TextStyle(color: p.blueText, fontSize: 12.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('• ${'tip_details_visible'.tr}', style: TextStyle(color: p.textMuted, fontSize: 11)),
                const SizedBox(height: 3),
                Text('• ${'tip_original_valid'.tr}', style: TextStyle(color: p.textMuted, fontSize: 11)),
                const SizedBox(height: 3),
                Text('• ${'tip_avoid_glare'.tr}', style: TextStyle(color: p.textMuted, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Footer (Retake/Replace / Submit / Delete) ----------------
  Widget _buildFooterButtons(DriverPalette p) {
    return Obx(() {
      final isExistingOnServer = controller.remoteUrl.value.isNotEmpty && controller.filePath.value.isEmpty;
      final isLocked = controller.isReadOnly;

      if (isLocked) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(color: p.bg, border: Border(top: BorderSide(color: p.divider))),
          child: GestureDetector(
            onTap: controller.onBackPressed,
            child: Container(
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
                  Icon(Icons.lock_outline, color: p.greenText, size: 16),
                  const SizedBox(width: 6),
                  Text('doc_verified_locked'.tr, style: TextStyle(color: p.greenText, fontSize: 13, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        );
      }

      if (isExistingOnServer) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(color: p.bg, border: Border(top: BorderSide(color: p.divider))),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: controller.onRetakeReplace,
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: p.fieldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.gradientBlue.withValues(alpha: 0.5)),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_outlined, color: p.blueText, size: 15),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'replace_document'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.blueText, fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (controller.existingDocumentId != null && controller.existingDocumentId!.isNotEmpty) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: controller.onDeleteDocument,
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: p.redPillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.red.withValues(alpha: 0.4)),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.delete_outline_rounded, color: p.redText, size: 15),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'remove_action'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.redText, fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }

      // Case: Fresh document picked, ready to submit
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        decoration: BoxDecoration(color: p.bg, border: Border(top: BorderSide(color: p.divider))),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: controller.onRetakeReplace,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.gradientBlue.withValues(alpha: 0.5)),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.edit_outlined, color: p.blueText, size: 15),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'retake_replace'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.blueText, fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: controller.isSubmitting.value ? null : controller.onSubmitDocument,
                child: Container(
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
                  child: controller.isSubmitting.value
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4))
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                'submit_document'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.check_circle_outline, color: Colors.white, size: 16),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  String _formatDocStatus(String status) {
    switch (status.toLowerCase()) {
      case 'uploaded':
        return 'doc_status_uploaded'.tr;
      case 'under_review':
      case 'under review':
      case 'pending':
        return 'doc_status_pending'.tr;
      case 'verified':
      case 'approved':
        return 'doc_status_approved'.tr;
      case 'rejected':
        return 'doc_status_rejected'.tr;
      default:
        return status;
    }
  }
}
