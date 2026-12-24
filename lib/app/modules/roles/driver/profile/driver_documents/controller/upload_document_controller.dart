import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

import 'package:vmovexa/app/data/services/driver_service.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/modules/roles/driver/driver_dashboard/controller/driver_dashboard_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/home/controller/driver_home_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/controller/driver_profile_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_l10n.dart';
import '../view/document_submitted_view.dart';
import '../view/preview_document_view.dart';
import 'driver_documents_controller.dart';

class UploadDocumentController extends GetxController {
  UploadDocumentController({
    required this.documentTitle,
    required this.documentIcon,
    this.documentTypeKey = 'license',
    this.existingDocumentId,
    this.existingUrl,
    this.existingFileName,
    this.existingFileSize,
    this.existingStatus,
    this.isReadOnly = false,
  });

  DriverService get _driverService => DriverService.to;
  final ImagePicker _picker = ImagePicker();

  // ---------------- Which document this instance is for ----------------
  final String documentTitle;
  final IconData documentIcon;
  final String documentTypeKey;
  final String? existingDocumentId;
  final String? existingUrl;
  final String? existingFileName;
  final String? existingFileSize;
  final String? existingStatus;
  final bool isReadOnly;

  // ---------------- Stepper ----------------
  final RxInt currentStep = 1.obs; // 1=Upload, 2=Preview, 3=Submit, 4=Done
  List<String> get stepLabels => ['upload_action'.tr, 'preview'.tr, 'submit'.tr, 'done'.tr];

  // ---------------- File State ----------------
  final RxBool hasFile = false.obs;
  final RxString filePath = ''.obs; // local file path if picked
  final RxString remoteUrl = ''.obs; // server file URL if already uploaded
  final RxString fileName = ''.obs;
  final RxString fileSizeText = ''.obs;
  final RxString fileType = ''.obs;
  final RxString documentStatus = 'upload_action'.tr.obs;
  final Rxn<DateTime> uploadedOnDateTime = Rxn<DateTime>();

  final RxString previewQualityLabel = 'looks_good'.tr.obs;

  @override
  void onInit() {
    super.onInit();
    if (existingUrl != null && existingUrl!.isNotEmpty) {
      remoteUrl.value = existingUrl!;
      hasFile.value = true;
      fileName.value = existingFileName ?? existingUrl!.split('/').last;
      fileSizeText.value = existingFileSize ?? 'drv_doc_attached_size'.tr;
      documentStatus.value = existingStatus ?? 'drv_doc_uploaded'.tr;
      currentStep.value = 2; // Show preview directly
    }
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day} ${DriverL10n.shortMonth(local.month)} ${local.year}, ${DriverL10n.formatClock12(local, padHour: true)}';
  }

  String get uploadedOnText => uploadedOnDateTime.value == null ? '—' : _formatDateTime(uploadedOnDateTime.value!);

  Future<void> onPickFromCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
      if (photo != null) {
        await _processPickedFile(photo.path);
      }
    } catch (e) {
      final p = DriverPalette.current;
      Get.snackbar('common.error'.tr, '${'camera_error'.tr}: $e', backgroundColor: p.cardBg, colorText: p.redText);
    }
  }

  Future<void> onPickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (image != null) {
        await _processPickedFile(image.path);
      }
    } catch (e) {
      final p = DriverPalette.current;
      Get.snackbar('common.error'.tr, '${'gallery_error'.tr}: $e', backgroundColor: p.cardBg, colorText: p.redText);
    }
  }

  /// Picks a PDF, DOC, DOCX, or image file up to 10 MB (matching Web MultipleDocumentUploader).
  Future<void> onPickDocumentFile() async {
    try {
      final List<PlatformFile> files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'webp', 'doc', 'docx'],
      );
      if (files.isEmpty) return;
      final path = files.first.path;
      if (path == null || path.isEmpty) return;
      await _processPickedFile(path);
    } catch (e) {
      final p = DriverPalette.current;
      Get.snackbar('common.error'.tr, '${'upload_failed'.tr}: $e', backgroundColor: p.cardBg, colorText: p.redText);
    }
  }

  Future<void> _processPickedFile(String path) async {
    final file = File(path);
    if (!await file.exists()) return;

    final bytes = await file.length();
    if (bytes > 10 * 1024 * 1024) {
      final p = DriverPalette.current;
      Get.snackbar(
        'validation_error'.tr,
        'driver_doc_max_size_err'.tr,
        backgroundColor: p.cardBg,
        colorText: p.redText,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final mb = (bytes / (1024 * 1024)).toStringAsFixed(2);
    final ext = path.split('.').last.toUpperCase();
    final name = path.split(Platform.pathSeparator).last;

    filePath.value = path;
    remoteUrl.value = ''; // replaced by newly picked local file
    hasFile.value = true;
    fileName.value = name;
    fileSizeText.value = '$mb ${'drv_unit_mb'.tr}';
    fileType.value = ext;
    uploadedOnDateTime.value = DateTime.now();

    currentStep.value = 2;
    Get.to(() => const PreviewDocumentView());
  }

  // ---------------- Step 2: Preview & Replace ----------------
  void onRetakeReplace() {
    final p = DriverPalette.current;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'replace_document'.tr,
              style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'select_new_image_replace'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.camera_alt_outlined, color: AppTheme.gradientPink),
              title: Text('take_photo'.tr, style: TextStyle(color: p.textPrimary)),
              onTap: () {
                Get.back();
                onPickFromCamera();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.photo_library_outlined, color: p.cyanText),
              title: Text('choose_from_gallery'.tr, style: TextStyle(color: p.textPrimary)),
              onTap: () {
                Get.back();
                onPickFromGallery();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.picture_as_pdf_outlined, color: p.greenText),
              title: Text('choose_file_pdf_doc'.tr, style: TextStyle(color: p.textPrimary)),
              onTap: () {
                Get.back();
                onPickDocumentFile();
              },
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // ---------------- Step 3 -> 4: Submit ----------------
  final RxBool isSubmitting = false.obs;
  final RxString reviewStatusLabel = 'Under Review'.obs;
  final RxString expectedReviewTime = 'Within 24 - 48 hours'.obs;
  final Rxn<DateTime> submittedOnDateTime = Rxn<DateTime>();

  String get submittedOnText => submittedOnDateTime.value == null ? '—' : _formatDateTime(submittedOnDateTime.value!);

  Future<void> onSubmitDocument() async {
    if (filePath.value.isEmpty && remoteUrl.value.isEmpty) {
      final p = DriverPalette.current;
      Get.snackbar('missing_file'.tr, 'select_doc_first'.tr, backgroundColor: p.cardBg, colorText: p.textPrimary);
      return;
    }

    // If already on server and hasn't changed, go back
    if (filePath.value.isEmpty && remoteUrl.value.isNotEmpty) {
      Get.back();
      return;
    }

    currentStep.value = 3;
    isSubmitting.value = true;
    try {
      // 1. Upload file to server via POST /uploads
      final uploadRes = await _driverService.uploadFile(
        filePath: filePath.value,
        purpose: 'document',
      );

      String? uploadedUrl;
      String? uploadedFileName;
      String? uploadedFileSize;
      String? uploadedFileType;

      if (uploadRes.success && uploadRes.data != null) {
        uploadedUrl = uploadRes.data?['url']?.toString() ??
            uploadRes.data?['file_url']?.toString() ??
            uploadRes.data?['path']?.toString();
        uploadedFileName = uploadRes.data?['fileName']?.toString();
        uploadedFileSize = uploadRes.data?['fileSize']?.toString();
        uploadedFileType = uploadRes.data?['fileType']?.toString();
      }

      if (uploadedUrl == null || uploadedUrl.isEmpty) {
        throw Exception('drv_err_missing_upload_url'.tr);
      }

      // Map doc title to valid API type (license, aadhaar, pan, medical, badge, insurance)
      String apiType = documentTypeKey.toLowerCase();
      if (apiType.contains('license') || apiType.contains('dl') || apiType.contains('driving')) {
        apiType = 'license';
      } else if (apiType.contains('aadhaar') || apiType.contains('aadhar') || apiType.contains('id') || apiType.contains('kyc')) {
        apiType = 'aadhaar';
      } else if (apiType.contains('pan')) {
        apiType = 'pan';
      } else if (apiType.contains('medical') || apiType.contains('fitness')) {
        apiType = 'medical';
      } else if (apiType.contains('insurance') || apiType.contains('contract') || apiType.contains('agreement') || apiType.contains('depot')) {
        apiType = 'insurance';
      } else if (apiType.contains('badge') || apiType.contains('training')) {
        apiType = 'badge';
      } else if (apiType.contains('other')) {
        apiType = 'other';
      }

      // 2. Register document via POST /me/driver/documents
      final finalFileName = fileName.value.isNotEmpty ? fileName.value : (uploadedFileName ?? 'drv_doc_fallback'.tr);
      final finalFileSize = fileSizeText.value.isNotEmpty ? fileSizeText.value : (uploadedFileSize ?? 'drv_doc_attached_size'.tr);

      await _driverService.uploadDocumentRecord(
        type: apiType,
        url: uploadedUrl,
        docName: documentTitle,
        fileName: finalFileName,
        fileSize: finalFileSize,
        fileType: fileType.value.isNotEmpty ? fileType.value : (uploadedFileType ?? 'IMAGE'),
      );

      submittedOnDateTime.value = DateTime.now();
      remoteUrl.value = uploadedUrl;
      currentStep.value = 4;

      // Refresh documents controller
      if (Get.isRegistered<DriverDocumentsController>()) {
        DriverDocumentsController.to.fetchDocuments();
      }
      // Refresh profile controller
      if (Get.isRegistered<DriverProfileController>()) {
        Get.find<DriverProfileController>().fetchProfile();
      }
      // Refresh home dashboard
      if (Get.isRegistered<DriverHomeController>()) {
        Get.find<DriverHomeController>().fetchDashboardData();
      }

      Get.off(() => const DocumentSubmittedView());
    } catch (e) {
      final p = DriverPalette.current;
      Get.snackbar(
        'submission_failed'.tr,
        'error_uploading_document'.trParams({'error': e.toString()}),
        backgroundColor: p.cardBg,
        colorText: p.redText,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  void onBackPressed() => Get.back();

  void onInfoTap() {
    final p = DriverPalette.current;
    Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        title: Text('doc_guidelines'.tr, style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold)),
        content: Text(
          'doc_guidelines_content'.tr,
          style: TextStyle(color: p.textSecondary, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('got_it'.tr, style: const TextStyle(color: AppTheme.gradientBlue))),
        ],
      ),
    );
  }

  // ---------------- Post-submit actions ----------------
  void onGoToDashboard() {
    if (Get.isRegistered<DriverDashboardController>()) {
      Get.find<DriverDashboardController>().selectedNavIndex.value = 0;
    }
    Get.offAllNamed(Routes.DRIVER_DASHBOARD);
  }

  void onGoToDocumentsRoster() {
    if (Get.isRegistered<DriverDocumentsController>()) {
      DriverDocumentsController.to.fetchDocuments();
    }
    bool found = false;
    Get.until((route) {
      if (route.settings.name == Routes.DRIVER_DOCUMENT) {
        found = true;
        return true;
      }
      return route.isFirst;
    });
    if (!found) {
      Get.offNamed(Routes.DRIVER_DOCUMENT);
    }
  }

  void onUploadAnotherDocument() {
    onGoToDocumentsRoster();
  }

  Future<void> onDeleteDocument() async {
    final id = existingDocumentId;
    if (id == null || id.isEmpty) {
      Get.back();
      return;
    }

    final p = DriverPalette.current;
    Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text('remove_document'.tr, style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold)),
        content: Text(
          'confirm_remove_document'.trParams({'title': documentTitle}),
          style: TextStyle(color: p.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr, style: TextStyle(color: p.textMuted))),
          TextButton(
            onPressed: () async {
              Get.back(); // close dialog
              final res = await _driverService.deleteDocument(id);
              final cur = DriverPalette.current;
              if (res.success) {
                Get.snackbar('deleted'.tr, 'doc_deleted_success'.tr, backgroundColor: cur.cardBg, colorText: cur.textPrimary);
                if (Get.isRegistered<DriverDocumentsController>()) {
                  await DriverDocumentsController.to.fetchDocuments();
                }
                if (Get.isRegistered<DriverProfileController>()) {
                  Get.find<DriverProfileController>().fetchProfile();
                }
                Get.back(); // exit preview
              } else {
                Get.snackbar('common.error'.tr, res.message ?? 'failed_to_delete_document'.tr, backgroundColor: cur.cardBg, colorText: cur.redText);
              }
            },
            child: Text('delete'.tr, style: TextStyle(color: p.redText)),
          ),
        ],
      ),
    );
  }
}
