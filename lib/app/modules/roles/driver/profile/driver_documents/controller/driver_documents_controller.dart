import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/driver_documents/controller/upload_document_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/driver_documents/model/document_requirement_model.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/driver_documents/view/preview_document_view.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/driver_documents/view/upload_document_view.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

import 'package:vmovexa/app/data/models/driver_models.dart';
import 'package:vmovexa/app/data/services/driver_service.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/controller/driver_profile_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_l10n.dart';

class DriverDocumentsController extends GetxController {
  static DriverDocumentsController get to => Get.find<DriverDocumentsController>();
  DriverService get _driverService => DriverService.to;

  final RxBool isLoading = false.obs;
  final RxList<DocumentRequirement> documents = <DocumentRequirement>[].obs;
  final RxList<DriverDocumentItem> rawDocuments = <DriverDocumentItem>[].obs;

  // ---------------- Driver Compliance & KYC Metrics (matching website) ----------------
  final Rxn<DriverProfileData> driverProfile = Rxn<DriverProfileData>();
  final RxBool isVerified = false.obs;
  final RxBool isRejected = false.obs;
  final RxString rejectionReason = ''.obs;
  final RxString dlNumber = '—'.obs;
  final RxString dlExpiry = '—'.obs;
  final RxString dlStatus = '—'.obs;
  final RxString assignedBus = 'Unassigned'.obs;
  final RxString activeShift = '—'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDocuments();
  }

  Future<void> fetchDocuments() async {
    isLoading.value = true;
    try {
      // 1. Fetch driver profile metrics
      await _fetchDriverProfile();

      // 2. Fetch driver uploaded documents
      final response = await _driverService.getDocuments();
      if (response.success && response.data != null) {
        rawDocuments.assignAll(response.data!);
        _buildDocumentList(response.data!);
      } else {
        _buildDocumentList([]);
      }
    } catch (e) {
      debugPrint('DriverDocumentsController fetch error: $e');
      _buildDocumentList([]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchDriverProfile() async {
    try {
      final res = await _driverService.getProfile();
      if (res.success && res.data != null) {
        final p = res.data!;
        driverProfile.value = p;
        dlNumber.value = p.licenseNumber?.isNotEmpty == true ? p.licenseNumber! : '—';
        dlExpiry.value = p.licenseExpiry?.isNotEmpty == true ? p.licenseExpiry! : '—';
        if (p.assignedVehicle != null) {
          assignedBus.value = p.assignedVehicle!.displayName;
        } else if (p.assignedBusNumber?.isNotEmpty == true) {
          assignedBus.value = p.assignedBusNumber!;
        } else {
          assignedBus.value = 'Unassigned';
        }

        final statusStr = (p.status ?? '').toLowerCase();
        final rej = p.rejectionReason ??
            (p.notes != null && RegExp(r'\[Rejection Reason\]:\s*([^\n\r]+)', caseSensitive: false).firstMatch(p.notes!) != null
                ? RegExp(r'\[Rejection Reason\]:\s*([^\n\r]+)', caseSensitive: false).firstMatch(p.notes!)!.group(1)!.trim()
                : null);

        isRejected.value = statusStr == 'rejected' || p.kycRejected == true || (rej != null && rej.isNotEmpty);
        if (rej != null && rej.isNotEmpty) {
          rejectionReason.value = rej;
        } else if (isRejected.value) {
          rejectionReason.value = 'drv_doc_rejected_reason'.tr;
        }

        final isDocVerified = p.documentsVerified ?? p.verified ?? p.aadhaarVerified ?? false;
        isVerified.value = !isRejected.value && isDocVerified;

        dlStatus.value = p.dlStatus?.isNotEmpty == true
            ? p.dlStatus!
            : (isRejected.value
                ? 'Rejected'
                : (isVerified.value ? 'Valid' : 'Under Review'));

        if (p.activeShift?.isNotEmpty == true) {
          activeShift.value = p.activeShift!;
        }
      }

      // If active shift is not present on profile, query today's schedule for shift type
      if (activeShift.value == '—') {
        try {
          final schedRes = await _driverService.getTodaySchedule();
          if (schedRes.success && schedRes.data != null) {
            final shiftType = schedRes.data!.shift?.shiftType ??
                schedRes.data!.schedules.firstOrNull?.shiftTypeLabel;
            if (shiftType != null && shiftType.isNotEmpty) {
              activeShift.value = shiftType;
            }
          }
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('Error fetching driver profile for documents: $e');
    }
  }

  String normalizeDocType(String? raw) {
    if (raw == null || raw.isEmpty) return 'other';
    final n = raw.toLowerCase().trim();
    if (n.contains('dl') || n.contains('license') || n.contains('licence') || n.contains('driving')) {
      return 'license';
    }
    if (n.contains('aadhaar') || n.contains('aadhar') || n.contains('pan') || n.contains('kyc') || n.contains('identity') || n.contains('id')) {
      return 'aadhaar';
    }
    if (n.contains('medical') || n.contains('fitness') || n.contains('health')) {
      return 'medical';
    }
    if (n.contains('insurance') || n.contains('agreement') || n.contains('contract') || n.contains('depot')) {
      return 'insurance';
    }
    if (n.contains('badge') || n.contains('training') || n.contains('safety')) {
      return 'badge';
    }
    if (n.contains('other')) {
      return 'other';
    }
    return 'other';
  }

  void _buildDocumentList(List<DriverDocumentItem> apiDocs) {
    // 6 categories matching Web MultipleDocumentUploader.jsx
    final requiredTypes = <String, Map<String, dynamic>>{
      'aadhaar': {
        'title': 'ID Proof (Aadhaar / PAN)',
        'category': 'Identity & KYC',
        'icon': Icons.badge_outlined,
        'mandatory': true,
      },
      'license': {
        'title': 'Driving License',
        'category': 'Driving License',
        'icon': Icons.badge_outlined,
        'mandatory': true,
      },
      'insurance': {
        'title': 'Depot Agreement / Contract',
        'category': 'Depot Agreement & Contract',
        'icon': Icons.shield_outlined,
        'mandatory': true,
      },
      'medical': {
        'title': 'Medical Certificate',
        'category': 'Medical Certificate',
        'icon': Icons.medical_services_outlined,
        'mandatory': true,
      },
      'badge': {
        'title': 'Training & Safety',
        'category': 'Training & Safety',
        'icon': Icons.military_tech_outlined,
        'mandatory': false,
      },
      'other': {
        'title': 'Other Certificate',
        'category': 'Other Certificate',
        'icon': Icons.description_outlined,
        'mandatory': false,
      },
    };

    final List<DocumentRequirement> result = [];
    final Set<String> matchedSlots = {};

    // Group api docs by normalized category
    for (var doc in apiDocs) {
      final rawKey = doc.type ?? doc.typeLabel ?? '';
      final normKey = normalizeDocType(rawKey);

      DocumentReqStatus status = DocumentReqStatus.notUploaded;
      final s = (doc.status ?? '').toLowerCase();
      if (doc.isVerified || s == 'verified') {
        status = DocumentReqStatus.uploaded;
      } else if (s == 'rejected') {
        status = DocumentReqStatus.rejected;
      } else {
        status = DocumentReqStatus.underReview;
      }

      final info = requiredTypes[normKey] ?? {
        'title': doc.typeLabel ?? _capitalize(rawKey.isNotEmpty ? rawKey : 'drv_doc_fallback'.tr),
        'category': doc.typeLabel ?? 'drv_doc_compliance'.tr,
        'icon': Icons.description_outlined,
        'mandatory': false,
      };

      matchedSlots.add(normKey);

      String? validText;
      if (doc.expiryDate != null && doc.expiryDate!.isNotEmpty) {
        validText = 'valid_till_prefix'.trParams({'date': doc.expiryDate!});
      }

      final fileName = doc.fileName ?? (doc.url != null ? doc.url!.split('/').last : 'drv_doc_attached_file'.tr);

      result.add(DocumentRequirement(
        id: doc.id ?? normKey,
        title: DriverL10n.localizeDocTitle(normKey, info['title'] as String),
        category: DriverL10n.localizeDocCategory(normKey, info['category'] as String),
        docType: normKey,
        icon: info['icon'] as IconData,
        isMandatory: info['mandatory'] as bool,
        status: status,
        validTillText: validText,
        fileName: fileName,
        fileUrl: doc.url,
        fileSize: doc.fileSize,
        fileType: doc.fileType,
        uploadedAt: doc.uploadedAt,
      ));
    }

    // Add remaining required slots that haven't been uploaded yet
    requiredTypes.forEach((key, info) {
      if (!matchedSlots.contains(key)) {
        result.add(DocumentRequirement(
          id: key,
          title: DriverL10n.localizeDocTitle(key, info['title'] as String),
          category: DriverL10n.localizeDocCategory(key, info['category'] as String),
          docType: key,
          icon: info['icon'] as IconData,
          isMandatory: info['mandatory'] as bool,
          status: DocumentReqStatus.notUploaded,
        ));
      }
    });

    documents.assignAll(result);

    // Profile is authoritative for driver document verification, matching Web DriverDocumentsPage.jsx
    final p = driverProfile.value;
    if (p != null) {
      final isDocVerified = p.documentsVerified ?? p.verified ?? p.aadhaarVerified ?? false;
      isVerified.value = !isRejected.value && isDocVerified;
    }
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  Future<void> onRefresh() async => fetchDocuments();

  void onBackPressed() => Get.back();

  void onInfoTap() {
    final p = DriverPalette.current;
    Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text('doc_guidelines'.tr, style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
        content: Text(
          'driver_docs_guidelines_content'.tr,
          style: TextStyle(color: p.textSecondary, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('got_it'.tr, style: const TextStyle(color: AppTheme.gradientBlue, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> deleteDocument(String id) async {
    final p = DriverPalette.current;
    Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        title: Text('delete_document'.tr, style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold)),
        content: Text('delete_doc_confirm'.tr, style: TextStyle(color: p.textSecondary)),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr, style: TextStyle(color: p.textMuted))),
          TextButton(
            onPressed: () async {
              Get.back();
              final res = await _driverService.deleteDocument(id);
              final cur = DriverPalette.current;
              if (res.success) {
                Get.snackbar('deleted'.tr, 'doc_deleted_success'.tr, backgroundColor: cur.cardBg, colorText: cur.textPrimary);
                await fetchDocuments();
                if (Get.isRegistered<DriverProfileController>()) {
                  Get.find<DriverProfileController>().fetchProfile();
                }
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

  void onDocumentTap(DocumentRequirement doc) {
    Get.delete<UploadDocumentController>(force: true);
    final isLocked = isVerified.value && !isRejected.value;

    if (doc.status == DocumentReqStatus.notUploaded) {
      if (isLocked) {
        final p = DriverPalette.current;
        Get.snackbar(
          'verified'.tr,
          'doc_verified_locked'.tr,
          backgroundColor: p.cardBg,
          colorText: p.greenText,
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      Get.put(UploadDocumentController(
        documentTitle: doc.title,
        documentIcon: doc.icon,
        documentTypeKey: doc.docType,
      ));
      Get.to(() => const UploadDocumentView());
    } else {
      Get.put(UploadDocumentController(
        documentTitle: doc.title,
        documentIcon: doc.icon,
        documentTypeKey: doc.docType,
        existingDocumentId: doc.id,
        existingUrl: doc.fileUrl,
        existingFileName: doc.fileName,
        existingFileSize: doc.fileSize,
        existingStatus: doc.status.label,
        isReadOnly: isLocked || (doc.status == DocumentReqStatus.uploaded && !isRejected.value),
      ));
      Get.to(() => const PreviewDocumentView());
    }
  }
}
