import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/driver_documents/view/upload_doc_stepper.dart' show UploadDocStepper;
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_l10n.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controller/upload_document_controller.dart';

class UploadDocumentView extends GetView<UploadDocumentController> {
  const UploadDocumentView({super.key});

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
                  const SizedBox(height: 18),
                  Obx(() => UploadDocStepper(currentStep: controller.currentStep.value, stepLabels: controller.stepLabels)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.gradientBlue.withValues(alpha: 0.25),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Icon(controller.documentIcon, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(DriverL10n.localizeDocTitle(controller.documentTypeKey, controller.documentTitle), style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text('take_photo_sub'.tr, style: TextStyle(color: p.textMuted, fontSize: 11.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: _PickOptionCard(
                          icon: Icons.camera_alt_outlined,
                          label: 'take_photo'.tr,
                          onTap: controller.onPickFromCamera,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _PickOptionCard(
                          icon: Icons.photo_library_outlined,
                          label: 'choose_from_gallery'.tr,
                          onTap: controller.onPickFromGallery,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _PickOptionCard(
                    icon: Icons.upload_file_outlined,
                    label: 'choose_file_pdf_doc'.tr,
                    onTap: controller.onPickDocumentFile,
                  ),
                  const SizedBox(height: 22),
                  _buildTipsCard(p),
                ],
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
          child: Text('upload_document'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 17.5, fontWeight: FontWeight.w700)),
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
}

// =====================================================================
// Pick option card (Take Photo / Choose from Gallery)
// =====================================================================
class _PickOptionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickOptionCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.gradientBlue.withValues(alpha: 0.25)),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(gradient: AppTheme.primaryGradient, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 10),
            Text(label, textAlign: TextAlign.center, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
