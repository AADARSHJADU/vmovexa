import 'package:get/get.dart';

/// Shared localization helpers for Driver dates, clock times, durations,
/// units, statuses, timezones, SLA badges, and fallback labels.
abstract final class DriverL10n {
  static const List<String> _shortMonthKeys = [
    'month_jan',
    'month_feb',
    'month_mar',
    'month_apr',
    'month_may',
    'month_jun',
    'month_jul',
    'month_aug',
    'month_sep',
    'month_oct',
    'month_nov',
    'month_dec',
  ];

  static const List<String> _fullMonthKeys = [
    'fin_full_month_jan',
    'fin_full_month_feb',
    'fin_full_month_mar',
    'fin_full_month_apr',
    'fin_full_month_may',
    'fin_full_month_jun',
    'fin_full_month_jul',
    'fin_full_month_aug',
    'fin_full_month_sep',
    'fin_full_month_oct',
    'fin_full_month_nov',
    'fin_full_month_dec',
  ];

  /// Returns localized 3-letter month label (1 = Jan .. 12 = Dec).
  static String shortMonth(int month) {
    if (month >= 1 && month <= 12) return _shortMonthKeys[month - 1].tr;
    return '';
  }

  /// Returns localized full month name (1 = January .. 12 = December).
  static String fullMonth(int month) {
    if (month >= 1 && month <= 12) return _fullMonthKeys[month - 1].tr;
    return '';
  }

  /// Formats [date] as `dd MMM yyyy` using localized short months.
  static String formatDate(DateTime date, {bool padDay = true}) {
    final local = date.toLocal();
    final day = padDay ? local.day.toString().padLeft(2, '0') : '${local.day}';
    return '$day ${shortMonth(local.month)} ${local.year}';
  }

  /// Formats [date] as `MMM d, yyyy` using localized short months.
  static String formatShortMonthDayYear(DateTime date) {
    final local = date.toLocal();
    return '${shortMonth(local.month)} ${local.day}, ${local.year}';
  }

  /// Formats [date] as `MMMM d, yyyy` using localized full months.
  static String formatFullMonthDayYear(DateTime date) {
    final local = date.toLocal();
    return '${fullMonth(local.month)} ${local.day}, ${local.year}';
  }

  /// Formats [date] as `MMMM d` using localized full months.
  static String formatFullMonthDay(DateTime date) {
    final local = date.toLocal();
    return '${fullMonth(local.month)} ${local.day}';
  }

  /// Formats 12-hour clock time using localized AM/PM labels.
  static String formatClock12(DateTime date, {bool padHour = true}) {
    final local = date.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final hourStr = padHour ? hour12.toString().padLeft(2, '0') : '$hour12';
    final minuteStr = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'pm_label'.tr : 'am_label'.tr;
    return '$hourStr:$minuteStr $period';
  }

  /// Formats ISO/string date to `dd MMM yyyy` (returns `'—'` if empty).
  static String formatDateString(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      return formatDate(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  /// Formats ISO/string time to `h:mm AM/PM` (returns `'—'` if empty).
  static String formatTimeString(String? raw, {bool padHour = false}) {
    if (raw == null || raw.isEmpty) return '—';
    try {
      return formatClock12(DateTime.parse(raw), padHour: padHour);
    } catch (_) {
      return raw;
    }
  }

  /// Formats ISO date string as `dd/MM/yyyy · hh:mm AM/PM`.
  static String formatSlashDateTimeString(String? raw, {String emptyFallbackKey = 'recent'}) {
    if (raw == null || raw.isEmpty) return emptyFallbackKey.tr;
    try {
      final dt = DateTime.parse(raw).toLocal();
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      return '$day/$month/${dt.year} · ${formatClock12(dt, padHour: true)}';
    } catch (_) {
      return raw;
    }
  }

  /// Computes duration between two ISO timestamps using localized unit labels.
  static String computeDuration(String? startRaw, String? endRaw) {
    if (startRaw == null || endRaw == null) return '—';
    try {
      final s = DateTime.parse(startRaw).toLocal();
      final e = DateTime.parse(endRaw).toLocal();
      final diff = e.difference(s);
      if (diff.isNegative) return '—';
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      if (h > 0) return '$h${'drv_unit_h'.tr} $m${'drv_unit_m'.tr}';
      if (m > 0) return '$m ${'mins_suffix'.tr}';
      return '${diff.inSeconds % 60}${'drv_unit_s'.tr}';
    } catch (_) {
      return '—';
    }
  }

  /// Formats a numeric/string distance with the localized km unit.
  static String formatDistanceKm(Object? km) {
    if (km == null) return '—';
    final s = km.toString().trim();
    if (s.isEmpty || s == '—') return '—';
    return '$s ${'km_short'.tr}';
  }

  /// Returns localized timezone display label for a timezone code.
  static String localizeTimezone(String code, {String? fallback}) {
    switch (code) {
      case 'Asia/Kolkata':
        return 'drv_tz_kolkata'.tr;
      case 'UTC':
        return 'drv_tz_utc'.tr;
      case 'America/New_York':
        return 'drv_tz_new_york'.tr;
      case 'Europe/London':
        return 'drv_tz_london'.tr;
      default:
        return fallback ?? code;
    }
  }

  /// Localizes known fallback labels (driver role, routes, shifts, statuses, depots, SLA tags).
  static String localizeLabel(String? raw, {String? fallbackKey}) {
    if (raw == null || raw.trim().isEmpty) {
      return fallbackKey != null ? fallbackKey.tr : '—';
    }
    final trimmed = raw.trim();
    switch (trimmed) {
      case 'Driver':
        return 'driver'.tr;
      case 'Commercial Driver':
        return 'drv_commercial_driver'.tr;
      case 'VMOVEXA Transit':
        return 'drv_transit_brand'.tr;
      case 'VMOVEXA Fleet':
        return 'drv_fleet_brand'.tr;
      case 'ACTIVE DRIVER':
        return 'drv_active_driver'.tr;
      case 'ACTIVE':
      case 'Active':
        return 'active'.tr;
      case 'INACTIVE':
      case 'Inactive':
        return 'inactive'.tr;
      case 'ON DUTY':
      case 'On Duty':
        return 'on_duty'.tr;
      case 'OFF DUTY':
      case 'Off Duty':
        return 'off_duty'.tr;
      case 'ON BREAK':
      case 'On Break':
        return 'on_break'.tr;
      case 'SUSPENDED':
      case 'Suspended':
        return 'suspended'.tr;
      case 'PENDING':
      case 'Pending':
        return 'pending'.tr;
      case 'EXPIRED':
      case 'Expired':
        return 'drv_status_expired'.tr;
      case 'Unassigned':
        return 'unassigned'.tr;
      case 'Not Assigned':
        return 'drv_not_assigned'.tr;
      case 'No Route Assigned':
        return 'drv_no_route_assigned'.tr;
      case 'Assigned Route':
        return 'drv_assigned_route'.tr;
      case 'Corridor Route':
        return 'drv_corridor_route'.tr;
      case 'Scheduled':
        return 'scheduled'.tr;
      case 'In Transit':
        return 'drv_in_transit_title'.tr;
      case 'Today':
        return 'today'.tr;
      case 'Upcoming':
        return 'upcoming'.tr;
      case 'Depot':
        return 'depot'.tr;
      case 'Terminus':
        return 'driver_routes.terminus'.tr;
      case 'Origin':
        return 'origin_label'.tr;
      case 'Destination':
        return 'destination_label'.tr;
      case '15 mins':
        return 'drv_headway_15_mins'.tr;
      case 'Recently':
        return 'recently'.tr;
      case 'Notification':
        return 'drv_notification_fallback'.tr;
      case 'Alerts':
        return 'drv_alerts_fallback'.tr;
      case 'Document':
        return 'drv_doc_fallback'.tr;
      case 'Attached':
        return 'drv_doc_attached_size'.tr;
      case 'Uploaded':
        return 'drv_doc_uploaded'.tr;
      case 'Under Review':
        return 'under_review'.tr;
      case 'Valid':
        return 'doc_valid'.tr;
      case 'Rejected':
        return 'rejected'.tr;
      case 'Within 24 - 48 hours':
        return 'drv_doc_review_eta_24_48'.tr;
      case 'Awaiting Dispatch':
        return 'drv_wo_awaiting_dispatch'.tr;
      case 'Central Maintenance Depot':
        return 'depot_central_maint'.tr;
      case 'Work Order':
        return 'drv_wo_title_fallback'.tr;
      case 'ROUTE':
        return 'drv_route_upper'.tr;
      case 'Incident Report':
        return 'drv_inc_report_fallback'.tr;
      case 'Incident':
        return 'drv_inc_fallback'.tr;
      case 'Action Logged':
        return 'action_logged'.tr;
      case 'System Operator':
        return 'drv_inc_system_operator'.tr;
      case 'Staff':
        return 'drv_inc_staff'.tr;
      case '2-4h SLA':
        return 'drv_wo_sla_2_4h'.tr;
      case '12h SLA':
        return 'drv_wo_sla_12h'.tr;
      case '24h SLA':
        return 'drv_wo_sla_24h'.tr;
      case '48h SLA':
        return 'drv_wo_sla_48h'.tr;
      case 'Beginner':
        return 'drv_level_beginner'.tr;
      case 'Advanced':
        return 'drv_level_advanced'.tr;
      case 'General':
        return 'ticket_category_general'.tr;
      case 'Support Request':
        return 'drv_ticket_support_request'.tr;
      case 'Support Ticket':
        return 'drv_service_ticket_default'.tr;
      case 'You':
        return 'drv_service_you'.tr;
      case 'Guide':
        return 'drv_help_guide_fallback'.tr;
      default:
        // Translate Bus #<id> or Route <num> patterns cleanly when synthesized as fallbacks
        if (trimmed.startsWith('Bus #')) {
          return 'drv_bus_numbered'.trParams({'id': trimmed.substring(5)});
        }
        return trimmed;
    }
  }

  /// Localizes driver account/duty/trip status tokens (`active`, `on_duty`, `inactive`, `suspended`, etc.).
  static String localizeStatus(String? raw, {String emptyFallbackKey = 'active_duty_label'}) {
    if (raw == null || raw.trim().isEmpty) return emptyFallbackKey.tr;
    final clean = raw.trim().toLowerCase().replaceAll(' ', '_');
    switch (clean) {
      case 'active_driver':
        return 'drv_active_driver'.tr;
      case 'active':
        return 'active'.tr;
      case 'inactive':
        return 'inactive'.tr;
      case 'on_duty':
        return 'on_duty'.tr;
      case 'off_duty':
        return 'off_duty'.tr;
      case 'on_break':
        return 'on_break'.tr;
      case 'suspended':
        return 'suspended'.tr;
      case 'pending':
        return 'pending'.tr;
      case 'expired':
        return 'drv_status_expired'.tr;
      case 'valid':
        return 'doc_valid'.tr;
      case 'under_review':
        return 'under_review'.tr;
      case 'rejected':
        return 'rejected'.tr;
      default:
        return raw.trim();
    }
  }

  /// Localizes shift type labels (`morning`, `evening`, `night`, `regular_day`, etc.).
  static String localizeShiftType(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final normalized = raw.trim().toLowerCase().replaceAll(' ', '_');
    switch (normalized) {
      case 'morning':
      case 'morning_shift':
      case 'morning_peak':
        return 'drv_shift_morning'.tr;
      case 'evening':
      case 'evening_shift':
      case 'evening_peak':
        return 'drv_shift_evening'.tr;
      case 'night':
      case 'night_shift':
      case 'night_shuttle':
        return 'drv_shift_night'.tr;
      case 'afternoon':
      case 'afternoon_shift':
        return 'drv_shift_afternoon'.tr;
      case 'regular_day':
      case 'regular':
      case 'day':
        return 'drv_shift_regular_day'.tr;
      case 'split':
      case 'split_shift':
        return 'drv_shift_split'.tr;
      default:
        return raw.trim();
    }
  }

  /// Localizes severity codes (`critical`, `high`, `medium`, `low`).
  static String localizeSeverity(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    switch (raw.trim().toLowerCase()) {
      case 'critical':
        return 'sev_critical'.tr;
      case 'high':
        return 'sev_high'.tr;
      case 'medium':
        return 'sev_medium'.tr;
      case 'low':
        return 'sev_low'.tr;
      default:
        return raw.trim();
    }
  }

  /// Localizes incident/log status codes (`open`, `in_progress`, `resolved`, `closed`, etc.).
  static String localizeIncidentStatus(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    switch (raw.trim().toLowerCase().replaceAll(' ', '_')) {
      case 'open':
        return 'stat_review'.tr;
      case 'in_progress':
        return 'stat_in_progress'.tr;
      case 'resolved':
        return 'stat_resolved'.tr;
      case 'closed':
        return 'stat_closed'.tr;
      case 'pending':
        return 'pending'.tr;
      case 'completed':
        return 'completed'.tr;
      case 'cancelled':
      case 'canceled':
        return 'status_cancelled'.tr;
      default:
        return raw.trim();
    }
  }

  /// Localizes a preformatted distance string such as `'18.5 km'` from models.
  static String localizeDistanceString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final trimmed = raw.trim();
    if (trimmed.toLowerCase().endsWith(' km')) {
      final numPart = trimmed.substring(0, trimmed.length - 3).trim();
      return formatDistanceKm(numPart);
    }
    return trimmed;
  }

  /// Localizes document requirement titles by canonical slot [docType] or fallback title.
  static String localizeDocTitle(String docType, String rawTitle) {
    switch (docType.toLowerCase()) {
      case 'aadhaar':
        return 'drv_doc_title_aadhaar'.tr;
      case 'license':
        return 'drv_doc_title_license'.tr;
      case 'insurance':
        return 'drv_doc_title_insurance'.tr;
      case 'medical':
        return 'drv_doc_title_medical'.tr;
      case 'badge':
        return 'drv_doc_title_badge'.tr;
      case 'other':
        return 'drv_doc_title_other'.tr;
      default:
        return localizeLabel(rawTitle);
    }
  }

  /// Localizes document requirement category labels by canonical slot [docType] or fallback category.
  static String localizeDocCategory(String docType, String rawCategory) {
    switch (docType.toLowerCase()) {
      case 'aadhaar':
        return 'drv_doc_cat_identity'.tr;
      case 'license':
        return 'drv_doc_title_license'.tr;
      case 'insurance':
        return 'drv_doc_cat_insurance'.tr;
      case 'medical':
        return 'drv_doc_title_medical'.tr;
      case 'badge':
        return 'drv_doc_title_badge'.tr;
      case 'other':
        return 'drv_doc_title_other'.tr;
      default:
        return rawCategory == 'Compliance Document'
            ? 'drv_doc_compliance'.tr
            : rawCategory;
    }
  }

  /// Localizes help & support fallback text when equal to built-in English defaults.
  static String localizeHelpFallback(String raw) {
    switch (raw) {
      case 'Transit Emergency SOS':
        return 'drv_help_sos_badge'.tr;
      case 'Direct line to Central Transit Control Room & Breakdown Towing.':
        return 'drv_help_sos_desc'.tr;
      case 'Call Control Room Now':
        return 'drv_help_sos_cta'.tr;
      case 'Driver Help & Documentation':
        return 'drv_help_page_title'.tr;
      case '24/7 Transit dispatch helpline, emergency road assistance, and driver operating manuals.':
        return 'drv_help_page_summary'.tr;
      case 'Driver Handbook':
        return 'drv_help_guide_1_title'.tr;
      case 'SOP & Route regulations':
        return 'drv_help_guide_1_desc'.tr;
      case 'Towing & Recovery':
        return 'drv_help_guide_2_title'.tr;
      case 'Breakdown dispatch contacts':
        return 'drv_help_guide_2_desc'.tr;
      case 'First Aid Protocols':
        return 'drv_help_guide_3_title'.tr;
      case 'Passenger medical emergency SOP':
        return 'drv_help_guide_3_desc'.tr;
      case 'Depot Timetable':
        return 'drv_help_guide_4_title'.tr;
      case 'Shift roster & rest schedules':
        return 'drv_help_guide_4_desc'.tr;
      case 'Guide':
        return 'drv_help_guide_fallback'.tr;
      case 'Driver Transit Academy':
        return 'drv_academy_badge'.tr;
      case 'Driver Video Tutorials & On-Road SOPs':
        return 'drv_academy_title'.tr;
      case 'Simple and practical video guides for daily shift starts, GPS navigation, and emergency protocols.':
        return 'drv_academy_desc'.tr;
      case 'Beginner':
        return 'drv_level_beginner'.tr;
      case 'Advanced':
        return 'drv_level_advanced'.tr;
      case 'Driver Mobile App Onboarding & Shift Start':
        return 'drv_vid_1_title'.tr;
      case '4:10 min':
        return 'drv_vid_1_duration'.tr;
      case '5.1k views':
        return 'drv_vid_1_views'.tr;
      case 'Logging in with your driver ID, confirming assigned bus number, and doing pre-trip digital safety inspection.':
        return 'drv_vid_1_desc'.tr;
      case '00:00 Login & Biometrics':
        return 'drv_vid_1_ch1'.tr;
      case '01:20 Bus Checklist':
        return 'drv_vid_1_ch2'.tr;
      case '02:50 Start Trip':
        return 'drv_vid_1_ch3'.tr;
      case 'Live Route Navigation & Stop Timetable Sync':
        return 'drv_vid_2_title'.tr;
      case '5:25 min':
        return 'drv_vid_2_duration'.tr;
      case '3.8k views':
        return 'drv_vid_2_views'.tr;
      case 'Following GPS navigation, monitoring passenger stop timings, and handling dynamic road diversions.':
        return 'drv_vid_2_desc'.tr;
      case '00:00 Map Screen':
        return 'drv_vid_2_ch1'.tr;
      case '01:45 Audio Prompts':
        return 'drv_vid_2_ch2'.tr;
      case '03:30 Diversion Handling':
        return 'drv_vid_2_ch3'.tr;
      case 'Emergency SOS & Breakdown Incident Reporting':
        return 'drv_vid_3_title'.tr;
      case '3:50 min':
        return 'drv_vid_3_duration'.tr;
      case '4.6k views':
        return 'drv_vid_3_views'.tr;
      case 'How to trigger the one-touch SOS button to call the control room and dispatch towing during an accident.':
        return 'drv_vid_3_desc'.tr;
      case '00:00 SOS Button':
        return 'drv_vid_3_ch1'.tr;
      case '01:15 Voice Dispatch':
        return 'drv_vid_3_ch2'.tr;
      case '02:45 Passenger Safety':
        return 'drv_vid_3_ch3'.tr;
      case 'Submitting Fuel Receipts & Depot Shift End':
        return 'drv_vid_4_title'.tr;
      case '3:15 min':
        return 'drv_vid_4_duration'.tr;
      case '2.3k views':
        return 'drv_vid_4_views'.tr;
      case 'Snapping photos of fuel receipts, recording final odometer readings, and submitting shift log.':
        return 'drv_vid_4_desc'.tr;
      case '00:00 Receipt Upload':
        return 'drv_vid_4_ch1'.tr;
      case '01:20 Odometer Photo':
        return 'drv_vid_4_ch2'.tr;
      case '02:30 Handover Sign-off':
        return 'drv_vid_4_ch3'.tr;
      default:
        return raw;
    }
  }
}
