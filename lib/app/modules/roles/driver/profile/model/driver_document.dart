import 'package:flutter/material.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';

enum DocumentStatus { verified, underReview, uploaded, missing, rejected }

extension DocumentStatusX on DocumentStatus {
  Color get color {
    final p = DriverPalette.current;
    switch (this) {
      case DocumentStatus.verified:
        return p.green;
      case DocumentStatus.underReview:
        return p.amber;
      case DocumentStatus.uploaded:
        return p.textMuted;
      case DocumentStatus.missing:
      case DocumentStatus.rejected:
        return p.red;
    }
  }
}

class DriverDocument {
  final String id;
  final String title;
  final IconData icon;
  final DocumentStatus status;
  final String statusLabel; // "Verified", "Under Review", "2 Uploaded", "Missing"

  DriverDocument({
    required this.id,
    required this.title,
    required this.icon,
    required this.status,
    required this.statusLabel,
  });
}