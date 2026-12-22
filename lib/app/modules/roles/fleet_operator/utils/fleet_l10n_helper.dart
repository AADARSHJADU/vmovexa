import 'package:get/get.dart';

/// Shared localization helpers for Fleet Operator dates, clock times, months, and status labels.
abstract final class FleetL10n {
  static const List<String> _monthKeys = [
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

  /// Returns localized 3-letter month label (1 = Jan .. 12 = Dec).
  static String shortMonth(int month) {
    if (month >= 1 && month <= 12) return _monthKeys[month - 1].tr;
    return '';
  }

  /// Formats [date] as `dd MMM yyyy` using localized month names.
  static String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    return '$day ${shortMonth(date.month)} ${date.year}';
  }

  /// Formats clock time from [date] in 12-hour format using localized AM/PM labels.
  static String formatClock12(DateTime date, {bool padHour = true}) {
    final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final hourStr = padHour ? hour12.toString().padLeft(2, '0') : '$hour12';
    final minuteStr = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'pm_label'.tr : 'am_label'.tr;
    return '$hourStr:$minuteStr $period';
  }

  /// Formats [date] as `dd MMM yyyy, hh:mm AM/PM` with localized month and period.
  static String formatDateTime(DateTime date) {
    final local = date.toLocal();
    return '${formatDate(local)}, ${formatClock12(local, padHour: true)}';
  }

  /// Maps raw Fleet vehicle, driver, trip, depot, and incident statuses to localized labels.
  static String statusLabel(String? raw) {
    final norm = (raw ?? '').trim().toLowerCase().replaceAll(' ', '_');
    switch (norm) {
      case 'active':
        return 'status_active'.tr;
      case 'inactive':
        return 'inactive'.tr;
      case 'online':
        return 'online'.tr;
      case 'offline':
        return 'offline'.tr;
      case 'available':
        return 'available'.tr;
      case 'on_duty':
        return 'on_duty'.tr;
      case 'off_duty':
        return 'off_duty'.tr;
      case 'in_depot':
        return 'status_in_depot'.tr;
      case 'maintenance':
        return 'status_maintenance'.tr;
      case 'in_progress':
        return 'in_progress'.tr;
      case 'completed':
        return 'completed'.tr;
      case 'scheduled':
        return 'status_scheduled'.tr;
      case 'approved':
        return 'status_approved'.tr;
      case 'rejected':
        return 'status_rejected'.tr;
      case 'paused':
        return 'status_paused'.tr;
      case 'operational':
        return 'operational'.tr;
      case 'closed':
        return 'closed_label'.tr;
      case 'open':
        return 'open'.tr;
      case 'resolved':
        return 'resolved'.tr;
      default:
        return (raw ?? '').trim();
    }
  }

  /// Maps raw vehicle fuel/propulsion strings to localized labels.
  static String fuelTypeLabel(String? raw) {
    final lower = (raw ?? '').trim().toLowerCase();
    if (lower.contains('hybrid')) return 'fuel_hybrid_opt'.tr;
    if (lower.contains('cng')) return 'fuel_cng_opt'.tr;
    if (lower.contains('diesel')) return 'fuel_diesel_opt'.tr;
    if (lower.contains('electric') || lower == 'ev') {
      return 'fuel_electric_ev_opt'.tr;
    }
    return (raw ?? '').trim();
  }

  /// Maps backend role codes (`ROLE-FLEET-OPERATOR`, `ROLE-ADMIN`, etc.) to localized labels.
  static String roleLabel(String? raw) {
    final upper = (raw ?? '').trim().toUpperCase().replaceAll('ROLE-', '').replaceAll('_', ' ').replaceAll('-', ' ').trim();
    switch (upper) {
      case 'FLEET OPERATOR':
      case 'FLEET':
        return 'fleet_operator_role'.tr;
      case 'SUPERADMIN':
      case 'SUPER ADMIN':
        return 'role_super_admin'.tr;
      case 'TENANT ADMIN':
        return 'role_tenant_admin'.tr;
      case 'ADMIN':
        return 'tech_role_admin'.tr;
      default:
        return upper.isEmpty ? 'fleet_operator_role'.tr : upper;
    }
  }

  /// Maps fleet classification strings (`Intracity Transit`, etc.) to localized labels.
  static String fleetTypeLabel(String? raw) {
    switch ((raw ?? '').trim()) {
      case 'Intracity Transit':
        return 'fleet_type_intracity'.tr;
      case 'Intercity Line':
        return 'fleet_type_intercity'.tr;
      case 'Airport Express':
        return 'fleet_type_airport'.tr;
      case 'Corporate Charter':
        return 'fleet_type_corporate'.tr;
      case 'EV Clean Transit':
        return 'fleet_type_ev'.tr;
      case 'School Fleet':
        return 'fleet_type_school'.tr;
      default:
        return (raw ?? '').trim();
    }
  }

  /// Maps common operator designation strings to localized labels.
  static String designationLabel(String? raw) {
    final t = (raw ?? '').trim();
    if (t == 'Fleet Operator Lead') return 'default_designation_lead'.tr;
    return t;
  }

  /// Maps common operator department strings to localized labels.
  static String departmentLabel(String? raw) {
    final t = (raw ?? '').trim();
    if (t == 'Transit Operations') return 'default_dept_transit'.tr;
    return t;
  }

  /// Maps driver commercial license types to localized labels.
  static String licenseTypeLabel(String? raw) {
    switch ((raw ?? '').trim()) {
      case 'Commercial Heavy (HMV)':
        return 'license_hmv'.tr;
      case 'Light Motor Vehicle (LMV)':
        return 'license_lmv'.tr;
      case 'Commercial Driver License (CDL)':
        return 'license_cdl'.tr;
      default:
        return (raw ?? '').trim();
    }
  }

  /// Maps vehicle classification strings (`Non-Sleeper`, `24L Sleeper`, etc.) to localized labels.
  static String vehicleTypeLabel(String? raw) {
    switch ((raw ?? '').trim()) {
      case 'Non-Sleeper':
        return 'vt_non_sleeper'.tr;
      case '24L Sleeper':
        return 'vt_sleeper'.tr;
      case 'Mini Bus':
        return 'vt_mini_bus'.tr;
      case 'AC Bus':
        return 'vt_ac_bus'.tr;
      case 'Electric Bus':
        return 'vt_electric_bus'.tr;
      default:
        return (raw ?? '').trim();
    }
  }

  /// Maps shift names (`Morning Shift`, `Evening Shift`, etc.) to localized labels.
  static String shiftLabel(String? raw) {
    switch ((raw ?? '').trim()) {
      case 'Morning Shift':
        return 'shift_morning'.tr;
      case 'Evening Shift':
        return 'shift_evening'.tr;
      case 'Night Feeder':
        return 'shift_night_feeder'.tr;
      case 'Night Shift':
        return 'shift_night'.tr;
      case 'Split Roster':
        return 'shift_split_roster'.tr;
      case 'Custom Shift':
        return 'shift_custom'.tr;
      case 'Full Day':
        return 'shift_full_day'.tr;
      case 'Full Transit':
        return 'shift_full_transit'.tr;
      case '24/7 Operations':
        return 'shift_all_day_24h'.tr;
      default:
        return (raw ?? '').trim();
    }
  }

  /// Maps log/alert severity codes (`INFO`, `WARNING`, `CRITICAL`) to localized labels.
  static String severityLabel(String? raw) {
    switch ((raw ?? '').trim().toUpperCase()) {
      case 'CRITICAL':
        return 'critical'.tr;
      case 'WARNING':
        return 'warning'.tr;
      case 'INFO':
        return 'info'.tr;
      default:
        return (raw ?? '').trim();
    }
  }

  /// Formats 12-hour clock strings containing `AM` / `PM` using localized suffixes.
  static String formatClockString(String raw) {
    return raw
        .replaceAll(' AM', ' ${'am_label'.tr}')
        .replaceAll(' PM', ' ${'pm_label'.tr}');
  }
}
