import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_l10n_helper.dart';
import '../../../../../data/models/work_order_model.dart';
import '../../../../../data/services/auth_service.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../routes/app_routes.dart';

class TechnicianRequestDetailsController extends GetxController {
  final Rx<WorkOrderModel?> order = Rx<WorkOrderModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isSubmittingRating = false.obs;
  bool hasMutated = false;

  String orderId = '';

  static const List<String> suggestedRatingTags = [
    'Punctual SLA',
    'Fast Issue Resolution',
    'High Technical Skill',
    'Clear Communication',
    'Neat Wiring & Display Calibration',
    'Thorough Hardware Testing',
    'Clean On-Site Protocol',
    'Zero Rekeying Required',
  ];

  // Admin-panel aligned RBAC helper
  bool can(String rel) {
    final user =
        Get.isRegistered<AuthService>() ? AuthService.to.currentUser : null;
    if (user == null) return false;
    final perms = user.permissions;
    if (perms.isEmpty || perms.contains('*')) return true;
    final roleUpper = (user.role ?? '').toUpperCase();
    String portal = 'fleet';
    if (roleUpper.contains('SUPER')) {
      portal = 'superadmin';
    } else if (roleUpper.contains('TENANT') || roleUpper.contains('ADMIN')) {
      portal = 'admin';
    } else if (roleUpper.contains('FLEET')) {
      portal = 'fleet';
    }
    return perms.contains(rel) || perms.contains('$portal.$rel');
  }

  bool get canView => can('work_orders.view');

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      if (args['order'] is WorkOrderModel) {
        order.value = args['order'] as WorkOrderModel;
        orderId = order.value!.id;
      }
      if (orderId.isEmpty && args['orderId'] != null) {
        orderId = args['orderId'].toString();
      } else if (orderId.isEmpty && args['id'] != null) {
        orderId = args['id'].toString();
      }
    } else if (args is WorkOrderModel) {
      order.value = args;
      orderId = args.id;
    } else if (args is String && args.isNotEmpty) {
      orderId = args;
    }

    if (canView && orderId.isNotEmpty) {
      fetchOrderDetails();
    }
  }

  Future<void> fetchOrderDetails() async {
    if (!canView || orderId.isEmpty) return;
    isLoading.value = true;
    try {
      final res = await FleetService.to.getWorkOrder(orderId);
      if (res.success && res.data != null) {
        order.value = res.data;
      } else if (order.value == null) {
        Get.snackbar(
          'error'.tr,
          res.displayErrorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      if (order.value == null) {
        Get.snackbar(
          'error'.tr,
          'failed_load_tech_request_details'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> callTechnician() async {
    final phone = order.value?.technician?.phone.trim() ?? '';
    if (phone.isEmpty) {
      Get.snackbar(
        'technician'.tr,
        'no_phone_recorded_tech'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF6366F1),
        colorText: Colors.white,
      );
      return;
    }

    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        Get.snackbar(
          'technician'.tr,
          '${'tech_phone_prefix'.tr} $phone',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF6366F1),
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'technician'.tr,
        '${'dialing_prefix'.tr} $phone',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF6366F1),
        colorText: Colors.white,
      );
    }
  }

  Future<bool> submitTechnicianRating({
    required int rating,
    required String comment,
    required List<String> tags,
  }) async {
    if (orderId.isEmpty) return false;
    isSubmittingRating.value = true;
    try {
      final res = await FleetService.to.rateWorkOrder(orderId, {
        'rating': rating,
        'comment': comment.trim().isNotEmpty ? comment.trim() : null,
        'tags': tags,
      });

      if (res.success) {
        hasMutated = true;
        Get.snackbar(
          'success'.tr,
          'rating_submitted_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        await fetchOrderDetails();
        return true;
      } else {
        Get.snackbar(
          'error'.tr,
          res.displayErrorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'failed_submit_rating'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isSubmittingRating.value = false;
    }
  }

  void openEditOrder() async {
    if (order.value == null) return;
    final result = await Get.toNamed(
      Routes.CREATE_TECHNICIAN_REQUEST,
      arguments: {
        'order': order.value,
        'orderId': order.value!.id,
        'isEdit': true,
      },
    );
    if (result == true) {
      hasMutated = true;
      fetchOrderDetails();
    }
  }

  String statusLabel(String status) {
    switch (status.toLowerCase().trim()) {
      case 'submitted':
        return 'wo_status_submitted'.tr;
      case 'approved':
        return 'wo_status_approved'.tr;
      case 'dispatched':
        return 'wo_status_dispatched'.tr;
      case 'on_site':
        return 'wo_status_on_site'.tr;
      case 'resolved':
        return 'wo_status_resolved'.tr;
      case 'closed':
        return 'wo_status_closed'.tr;
      case 'rejected':
        return 'wo_status_rejected'.tr;
      default:
        return 'wo_status_unknown'.tr;
    }
  }

  String urgencyLabel(String urgency) {
    switch (urgency.toLowerCase().trim()) {
      case 'critical':
        return 'wo_urgency_critical'.tr;
      case 'high':
        return 'wo_urgency_high'.tr;
      case 'normal':
        return 'wo_urgency_normal'.tr;
      case 'low':
        return 'wo_urgency_low'.tr;
      default:
        return 'wo_urgency_unknown'.tr;
    }
  }

  String formatSlaText(WorkOrderSlaResult sla) {
    if (sla.kind == 'resolved') {
      return 'resolved_short'.tr;
    }
    final durationStr = sla.hours > 0
        ? 'hours_mins_fmt'.trParams({
            'hours': '${sla.hours}',
            'minutes': '${sla.minutes}',
          })
        : 'mins_fmt'.trParams({'minutes': '${sla.minutes}'});

    if (sla.kind == 'overdue') {
      return 'overdue_time_fmt'.trParams({'time': durationStr});
    }
    return 'time_left_fmt'.trParams({'time': durationStr});
  }

  String formatExactDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    try {
      return FleetL10n.formatDateTime(DateTime.parse(raw.trim()));
    } catch (_) {
      return raw;
    }
  }

  String formatRelativeTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'just_now_label'.tr;
    DateTime dt;
    try {
      dt = DateTime.parse(raw.trim());
    } catch (_) {
      return 'just_now_label'.tr;
    }
    final diffSec = DateTime.now().difference(dt).inSeconds;
    if (diffSec < 45) return 'just_now_label'.tr;
    if (diffSec < 90) return 'one_min_ago'.tr;
    if (diffSec < 3600) {
      return 'mins_ago_fmt'.trParams({'count': '${diffSec ~/ 60}'});
    }
    if (diffSec < 7200) return 'one_hour_ago'.tr;
    if (diffSec < 86400) {
      return 'hours_ago_fmt'.trParams({'count': '${diffSec ~/ 3600}'});
    }
    if (diffSec < 172800) return 'yesterday_label'.tr;
    return 'days_ago_fmt'.trParams({'count': '${diffSec ~/ 86400}'});
  }

  String roleBadgeLabel(String roleCode, bool isSystem) {
    if (isSystem) return 'system_actor'.tr;
    final r = roleCode.toUpperCase();
    if (r.contains('SUPER')) return 'role_super_admin'.tr;
    if (r.contains('TECH') || r.contains('CENTRAL')) return 'technician'.tr;
    if (r.contains('TENANT') || r.contains('ADMIN')) return 'role_tenant_admin'.tr;
    if (r.contains('FLEET') || r.contains('OPERATOR')) return 'fleet_operator'.tr;
    if (r.contains('DRIVER')) return 'driver_label'.tr;
    if (roleCode.trim().isEmpty) return 'system_actor'.tr;
    return roleCode
        .replaceFirst(RegExp(r'^ROLE[-_]', caseSensitive: false), '')
        .replaceAll(RegExp(r'[-_]'), ' ');
  }

  String eventKind(String event, String description) {
    final ev = event.toLowerCase();
    final desc = description.toLowerCase();
    if (ev == 'created' || desc.contains('created') || desc.contains('filed')) {
      return 'created';
    }
    if (desc.contains('dispatched') ||
        desc.contains('assigned') ||
        ev == 'assigned' ||
        ev == 'dispatched') {
      return 'assigned';
    }
    if (desc.contains('on_site') ||
        desc.contains('on site') ||
        desc.contains('arrival')) {
      return 'on_site';
    }
    if (desc.contains('resolved') || ev == 'resolved') {
      return 'resolved';
    }
    if (desc.contains('rejected') ||
        desc.contains('cancelled') ||
        ev == 'rejected') {
      return 'rejected';
    }
    return 'activity';
  }

  String eventBadgeLabel(String kind) {
    switch (kind) {
      case 'created':
        return 'event_request_created'.tr;
      case 'assigned':
        return 'event_tech_assigned'.tr;
      case 'on_site':
        return 'event_on_site_arrival'.tr;
      case 'resolved':
        return 'resolved_short'.tr;
      case 'rejected':
        return 'wo_status_rejected'.tr;
      default:
        return 'event_activity_log'.tr;
    }
  }

  List<Map<String, String>> extractAuditEntries(Map<String, dynamic> props) {
    if (props.isEmpty) return const [];
    final entries = <Map<String, String>>[];
    for (final entry in props.entries) {
      final k = entry.key;
      final v = entry.value;
      if (v == null || v is Map || v is List) continue;
      var valStr = v.toString().trim();
      if (valStr.isEmpty) continue;

      if (k == 'sla_due_at') {
        valStr = formatExactDateTime(valStr);
      } else if (valStr.length > 80) {
        valStr = '${valStr.substring(0, 80)}...';
      }

      entries.add({
        'label': _auditPropLabel(k),
        'value': valStr,
      });
    }
    return entries;
  }

  String _auditPropLabel(String key) {
    switch (key) {
      case 'bus_number':
        return 'audit_target_bus'.tr;
      case 'depot_name':
        return 'audit_depot_hub'.tr;
      case 'urgency':
        return 'urgency_short'.tr;
      case 'issue_category':
        return 'audit_category'.tr;
      case 'assigned_technician_name':
        return 'audit_assigned_tech'.tr;
      case 'assigned_by':
        return 'audit_assigned_by_id'.tr;
      case 'status':
        return 'status_short'.tr;
      case 'eta':
        return 'audit_target_eta'.tr;
      case 'sla_due_at':
        return 'audit_sla_deadline'.tr;
      case 'description':
        return 'audit_description'.tr;
      case 'resolution_notes':
        return 'audit_resolution_notes'.tr;
      case 'instructions':
        return 'audit_instructions'.tr;
      case 'severity':
        return 'audit_severity'.tr;
      default:
        return key.replaceAll('_', ' ');
    }
  }
}
