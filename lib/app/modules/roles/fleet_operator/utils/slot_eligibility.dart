import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';

/// Mirror of `fronted/utils/slotEligibility.js` for Fleet Operator scheduling,
/// driver roster, and driver assignment parity.
abstract final class SlotEligibility {
  static const List<String> validVehicleStatusList = [
    'on_route',
    'in_depot',
    'active',
    'moving',
    'idle',
  ];

  static const Set<String> _validVehicleStatusSet = {
    'on_route',
    'in_depot',
    'active',
    'moving',
    'idle',
  };

  static const Set<String> _activeDriverStatusSet = {
    'available',
    'on_duty',
  };

  static String _norm(dynamic v) => (v ?? '').toString().toLowerCase().trim();

  static RouteEligibilityResult evaluateRoute(String? rawStatus) {
    final status = _norm(rawStatus);
    if (status == 'active') {
      return RouteEligibilityResult(
        eligible: true,
        status: status,
        tag: 'eligibility.active'.tr,
        tone: EligibilityTone.emerald,
        reason: null,
      );
    }
    if (status == 'inactive') {
      return RouteEligibilityResult(
        eligible: false,
        status: status,
        tag: 'eligibility.inactive'.tr,
        tone: EligibilityTone.slate,
        reason: 'eligibility.route_inactive_reason'.tr,
      );
    }
    if (status == 'pending_approval' || status == 'pending') {
      return RouteEligibilityResult(
        eligible: false,
        status: status,
        tag: 'eligibility.pending_approval'.tr,
        tone: EligibilityTone.amber,
        reason: 'eligibility.route_pending_reason'.tr,
      );
    }
    if (status == 'rejected') {
      return RouteEligibilityResult(
        eligible: false,
        status: status,
        tag: 'eligibility.rejected'.tr,
        tone: EligibilityTone.rose,
        reason: 'eligibility.route_rejected_reason'.tr,
      );
    }
    return RouteEligibilityResult(
      eligible: false,
      status: status,
      tag: (rawStatus != null && rawStatus.trim().isNotEmpty)
          ? rawStatus.trim()
          : 'eligibility.unavailable'.tr,
      tone: EligibilityTone.slate,
      reason: 'eligibility.route_status_unavailable_reason'.trParams({
        'status': (rawStatus != null && rawStatus.trim().isNotEmpty)
            ? rawStatus.trim()
            : 'eligibility.unknown'.tr,
      }),
    );
  }

  static VehicleEligibilityResult evaluateVehicle(String? rawStatus) {
    final status = _norm(rawStatus);
    if (_validVehicleStatusSet.contains(status)) {
      final isMoving = status == 'on_route' || status == 'moving';
      return VehicleEligibilityResult(
        eligible: true,
        status: status,
        tag: isMoving
            ? 'eligibility.on_route_active'.tr
            : 'eligibility.in_depot_active'.tr,
        tone: EligibilityTone.emerald,
        reason: null,
      );
    }
    if (status == 'maintenance') {
      return VehicleEligibilityResult(
        eligible: false,
        status: status,
        tag: 'eligibility.maintenance'.tr,
        tone: EligibilityTone.amber,
        reason: 'eligibility.vehicle_maintenance_reason'.tr,
      );
    }
    if (status == 'offline' || status == 'inactive') {
      return VehicleEligibilityResult(
        eligible: false,
        status: status,
        tag: status == 'offline'
            ? 'eligibility.offline'.tr
            : 'eligibility.inactive'.tr,
        tone: EligibilityTone.rose,
        reason: 'eligibility.vehicle_offline_reason'.tr,
      );
    }
    if (status == 'pending_approval' || status == 'pending') {
      return VehicleEligibilityResult(
        eligible: false,
        status: status,
        tag: 'eligibility.pending_approval'.tr,
        tone: EligibilityTone.amber,
        reason: 'eligibility.vehicle_pending_reason'.tr,
      );
    }
    if (status == 'rejected') {
      return VehicleEligibilityResult(
        eligible: false,
        status: status,
        tag: 'eligibility.rejected'.tr,
        tone: EligibilityTone.rose,
        reason: 'eligibility.vehicle_rejected_reason'.tr,
      );
    }
    return VehicleEligibilityResult(
      eligible: false,
      status: status,
      tag: (rawStatus != null && rawStatus.trim().isNotEmpty)
          ? rawStatus.trim()
          : 'eligibility.unavailable'.tr,
      tone: EligibilityTone.slate,
      reason: 'eligibility.vehicle_status_unavailable_reason'.trParams({
        'status': (rawStatus != null && rawStatus.trim().isNotEmpty)
            ? rawStatus.trim()
            : 'eligibility.unknown'.tr,
      }),
    );
  }

  static DriverEligibilityResult evaluateDriverItem(DriverItemModel d) {
    return evaluateDriver(
      status: d.status,
      userStatus: d.userStatus,
      documentsVerified: d.documentsVerified,
      aadhaarVerified: d.aadhaarVerified,
      kycRejected: d.kycRejected,
      rejectionReason: d.rejectionReason,
    );
  }

  static DriverEligibilityResult evaluateDriver({
    required String status,
    String userStatus = '',
    bool documentsVerified = false,
    bool aadhaarVerified = false,
    bool kycRejected = false,
    String? rejectionReason,
  }) {
    final dutyStatus = _norm(status);
    final uStatus = _norm(userStatus);
    final isDocVerified = documentsVerified || aadhaarVerified;
    final isKycRejected = kycRejected ||
        ((rejectionReason != null && rejectionReason.trim().isNotEmpty) && !isDocVerified) ||
        dutyStatus == 'rejected';
    final isUserInactive = uStatus.isNotEmpty && uStatus != 'active';
    final isPendingApproval = dutyStatus == 'pending_approval' || dutyStatus == 'pending';
    final isBlocked = dutyStatus == 'compliance_blocked' || dutyStatus == 'blocked';
    final isOffDutyOrInactive =
        dutyStatus == 'off_duty' || dutyStatus == 'inactive' || dutyStatus == 'suspended';
    final isStatusActive =
        _activeDriverStatusSet.contains(dutyStatus) && !isUserInactive;
    final eligible = isStatusActive && isDocVerified && !isKycRejected;

    final EligibilityTagData statusTag;
    if (isUserInactive) {
      statusTag = EligibilityTagData(
        label: 'eligibility.not_active_account'.trParams({
          'status': uStatus == 'inactive' ? 'eligibility.inactive'.tr : uStatus,
        }),
        shortLabel: 'eligibility.not_active'.tr,
        tone: EligibilityTone.rose,
        kind: EligibilityKind.inactive,
      );
    } else if (isBlocked) {
      statusTag = EligibilityTagData(
        label: 'eligibility.not_active_blocked'.tr,
        shortLabel: 'eligibility.blocked_short'.tr,
        tone: EligibilityTone.rose,
        kind: EligibilityKind.blocked,
      );
    } else if (dutyStatus == 'rejected') {
      statusTag = EligibilityTagData(
        label: 'eligibility.not_active_rejected'.tr,
        shortLabel: 'eligibility.rejected'.tr,
        tone: EligibilityTone.rose,
        kind: EligibilityKind.rejected,
      );
    } else if (isPendingApproval) {
      statusTag = EligibilityTagData(
        label: 'eligibility.pending_approval'.tr,
        shortLabel: 'eligibility.approval_pending'.tr,
        tone: EligibilityTone.amber,
        kind: EligibilityKind.pending,
      );
    } else if (isOffDutyOrInactive) {
      statusTag = EligibilityTagData(
        label: dutyStatus == 'off_duty'
            ? 'eligibility.not_active_off_duty'.tr
            : 'eligibility.not_active'.tr,
        shortLabel: dutyStatus == 'off_duty'
            ? 'eligibility.not_active_off_duty_short'.tr
            : 'eligibility.not_active'.tr,
        tone: EligibilityTone.slate,
        kind: EligibilityKind.inactive,
      );
    } else if (dutyStatus == 'on_duty') {
      statusTag = EligibilityTagData(
        label: 'eligibility.active_on_duty'.tr,
        shortLabel: 'eligibility.active_on_duty_short'.tr,
        tone: EligibilityTone.blue,
        kind: EligibilityKind.active,
      );
    } else if (dutyStatus == 'available' || dutyStatus == 'active') {
      statusTag = EligibilityTagData(
        label: 'eligibility.active'.tr,
        shortLabel: 'eligibility.active'.tr,
        tone: EligibilityTone.emerald,
        kind: EligibilityKind.active,
      );
    } else {
      statusTag = EligibilityTagData(
        label: status.trim().isNotEmpty ? status.trim() : 'eligibility.not_active'.tr,
        shortLabel: status.trim().isNotEmpty ? status.trim() : 'eligibility.not_active'.tr,
        tone: EligibilityTone.slate,
        kind: EligibilityKind.inactive,
      );
    }

    final EligibilityTagData kycTag;
    if (isKycRejected) {
      kycTag = EligibilityTagData(
        label: 'eligibility.kyc_rejected'.tr,
        shortLabel: 'eligibility.kyc_rejected'.tr,
        tone: EligibilityTone.rose,
        kind: EligibilityKind.kycRejected,
      );
    } else if (isDocVerified) {
      kycTag = EligibilityTagData(
        label: 'eligibility.docs_verified'.tr,
        shortLabel: 'eligibility.docs_verified'.tr,
        tone: EligibilityTone.emerald,
        kind: EligibilityKind.verified,
      );
    } else {
      kycTag = EligibilityTagData(
        label: 'eligibility.doc_verification_pending'.tr,
        shortLabel: 'eligibility.doc_pending_short'.tr,
        tone: EligibilityTone.amber,
        kind: EligibilityKind.docPending,
      );
    }

    final optionTag = '${statusTag.shortLabel} · ${kycTag.shortLabel}';

    String? reason;
    if (!eligible) {
      final reasons = <String>[];
      if (!isStatusActive) {
        if (isPendingApproval) {
          reasons.add('eligibility.reason_driver_pending'.tr);
        } else if (isBlocked) {
          reasons.add('eligibility.reason_driver_blocked'.tr);
        } else if (dutyStatus == 'rejected') {
          reasons.add('eligibility.reason_driver_rejected'.tr);
        } else if (isUserInactive) {
          reasons.add('eligibility.reason_driver_account'.trParams({'status': uStatus}));
        } else if (dutyStatus == 'off_duty') {
          reasons.add('eligibility.reason_driver_off_duty'.tr);
        } else {
          reasons.add('eligibility.reason_driver_not_active'.tr);
        }
      }
      if (isKycRejected) {
        reasons.add('eligibility.reason_docs_rejected'.tr);
      } else if (!isDocVerified) {
        reasons.add('eligibility.reason_docs_pending'.tr);
      }
      reason = 'eligibility.driver_not_eligible_prefix'.trParams({
        'reasons': reasons.join(', '),
      });
    }

    return DriverEligibilityResult(
      eligible: eligible,
      isStatusActive: isStatusActive,
      isDocVerified: isDocVerified,
      isKycRejected: isKycRejected,
      status: dutyStatus,
      statusTag: statusTag,
      kycTag: kycTag,
      optionTag: optionTag,
      reason: reason,
    );
  }

  static String formatDriverOptionLabel({
    required String name,
    String phone = '',
    String empId = '',
    required DriverEligibilityResult eligibility,
    bool preferEmpId = false,
  }) {
    final identifier = preferEmpId
        ? (empId.isNotEmpty ? ' (#$empId)' : (phone.isNotEmpty ? ' ($phone)' : ''))
        : (phone.isNotEmpty ? ' ($phone)' : (empId.isNotEmpty ? ' (#$empId)' : ''));
    final displayName = name.trim().isNotEmpty ? name.trim() : 'driver_label'.tr;
    return '$displayName$identifier — [${eligibility.optionTag}]';
  }

  static List<DriverItemModel> sortDriverItems(List<DriverItemModel> list) {
    final copy = List<DriverItemModel>.from(list);
    copy.sort((a, b) {
      final ea = evaluateDriverItem(a);
      final eb = evaluateDriverItem(b);
      if (ea.eligible != eb.eligible) return ea.eligible ? -1 : 1;
      if (ea.isStatusActive != eb.isStatusActive) return ea.isStatusActive ? -1 : 1;
      if (ea.isDocVerified != eb.isDocVerified) return ea.isDocVerified ? -1 : 1;
      return 0;
    });
    return copy;
  }
}

enum EligibilityTone { emerald, blue, amber, rose, slate }

enum EligibilityKind { active, verified, pending, docPending, blocked, rejected, kycRejected, inactive }

class EligibilityTagData {
  final String label;
  final String shortLabel;
  final EligibilityTone tone;
  final EligibilityKind kind;

  const EligibilityTagData({
    required this.label,
    required this.shortLabel,
    required this.tone,
    required this.kind,
  });
}

class RouteEligibilityResult {
  final bool eligible;
  final String status;
  final String tag;
  final EligibilityTone tone;
  final String? reason;

  const RouteEligibilityResult({
    required this.eligible,
    required this.status,
    required this.tag,
    required this.tone,
    required this.reason,
  });
}

class VehicleEligibilityResult {
  final bool eligible;
  final String status;
  final String tag;
  final EligibilityTone tone;
  final String? reason;

  const VehicleEligibilityResult({
    required this.eligible,
    required this.status,
    required this.tag,
    required this.tone,
    required this.reason,
  });
}

class DriverEligibilityResult {
  final bool eligible;
  final bool isStatusActive;
  final bool isDocVerified;
  final bool isKycRejected;
  final String status;
  final EligibilityTagData statusTag;
  final EligibilityTagData kycTag;
  final String optionTag;
  final String? reason;

  const DriverEligibilityResult({
    required this.eligible,
    required this.isStatusActive,
    required this.isDocVerified,
    required this.isKycRejected,
    required this.status,
    required this.statusTag,
    required this.kycTag,
    required this.optionTag,
    required this.reason,
  });
}

/// Reusable dark-mode badge pill matching `EligibilityBadges.jsx`
class EligibilityTagPill extends StatelessWidget {
  final String label;
  final EligibilityTone tone;
  final EligibilityKind? kind;
  final bool showDot;

  const EligibilityTagPill({
    super.key,
    required this.label,
    this.tone = EligibilityTone.slate,
    this.kind,
    this.showDot = false,
  });

  Color _fgColor(FleetOpPalette p) {
    switch (tone) {
      case EligibilityTone.emerald:
        return p.greenText;
      case EligibilityTone.blue:
        return p.blueText;
      case EligibilityTone.amber:
        return p.amberText;
      case EligibilityTone.rose:
        return p.redText;
      case EligibilityTone.slate:
        return p.textSecondary;
    }
  }

  IconData get _icon {
    switch (kind) {
      case EligibilityKind.active:
      case EligibilityKind.verified:
        return Icons.check_circle_outline_rounded;
      case EligibilityKind.pending:
      case EligibilityKind.docPending:
        return Icons.schedule_rounded;
      case EligibilityKind.blocked:
      case EligibilityKind.rejected:
      case EligibilityKind.kycRejected:
        return Icons.block_rounded;
      case EligibilityKind.inactive:
      case null:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    final fg = _fgColor(p);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            )
          else
            Icon(_icon, size: 12, color: fg),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DriverEligibilityBadgeRow extends StatelessWidget {
  final DriverEligibilityResult eligibility;
  final bool compact;

  const DriverEligibilityBadgeRow({
    super.key,
    required this.eligibility,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        EligibilityTagPill(
          label: compact ? eligibility.statusTag.shortLabel : eligibility.statusTag.label,
          tone: eligibility.statusTag.tone,
          kind: eligibility.statusTag.kind,
        ),
        EligibilityTagPill(
          label: compact ? eligibility.kycTag.shortLabel : eligibility.kycTag.label,
          tone: eligibility.kycTag.tone,
          kind: eligibility.kycTag.kind,
        ),
      ],
    );
  }
}
