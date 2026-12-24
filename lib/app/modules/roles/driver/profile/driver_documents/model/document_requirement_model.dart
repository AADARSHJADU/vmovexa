import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';

enum DocumentReqStatus { uploaded, underReview, notUploaded, rejected }

extension DocumentReqStatusX on DocumentReqStatus {
  String get label {
    switch (this) {
      case DocumentReqStatus.uploaded:
        return 'verified'.tr;
      case DocumentReqStatus.underReview:
        return 'under_review'.tr;
      case DocumentReqStatus.notUploaded:
        return 'upload_action'.tr;
      case DocumentReqStatus.rejected:
        return 'rejected'.tr;
    }
  }

  Color get color {
    final p = DriverPalette.current;
    switch (this) {
      case DocumentReqStatus.uploaded:
        return p.greenText;
      case DocumentReqStatus.underReview:
        return p.amberText;
      case DocumentReqStatus.notUploaded:
        return p.blueText;
      case DocumentReqStatus.rejected:
        return p.redText;
    }
  }

  IconData get icon {
    switch (this) {
      case DocumentReqStatus.uploaded:
        return Icons.check_circle_rounded;
      case DocumentReqStatus.underReview:
        return Icons.access_time_rounded;
      case DocumentReqStatus.notUploaded:
        return Icons.file_upload_outlined;
      case DocumentReqStatus.rejected:
        return Icons.cancel_outlined;
    }
  }
}

class DocumentRequirement {
  final String id;
  final String title;
  final String category;
  final String docType;
  final IconData icon;
  final bool isMandatory;
  final DocumentReqStatus status;
  final String? validTillText; // null when not applicable
  final String? fileName;
  final String? fileUrl;
  final String? fileSize;
  final String? fileType;
  final String? uploadedAt;
  final String? rejectionReason;

  DocumentRequirement({
    required this.id,
    required this.title,
    this.category = 'Identity & KYC',
    this.docType = 'other',
    required this.icon,
    required this.isMandatory,
    required this.status,
    this.validTillText,
    this.fileName,
    this.fileUrl,
    this.fileSize,
    this.fileType,
    this.uploadedAt,
    this.rejectionReason,
  });
}
