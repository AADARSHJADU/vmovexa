import 'package:get/get.dart';

/// Shared localization helpers for Technician dates, clock times, dropdown labels,
/// subsystem status pills, priority tags, and relative timestamps.
abstract final class TechnicianL10n {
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
  static String formatClock12(
    DateTime date, {
    bool padHour = true,
    bool includeSeconds = false,
  }) {
    final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final hourStr = padHour ? hour12.toString().padLeft(2, '0') : '$hour12';
    final minuteStr = date.minute.toString().padLeft(2, '0');
    final secStr = includeSeconds ? ':${date.second.toString().padLeft(2, '0')}' : '';
    final period = date.hour >= 12 ? 'pm_label'.tr : 'am_label'.tr;
    return '$hourStr:$minuteStr$secStr $period';
  }

  /// Formats [date] as `dd MMM yyyy, hh:mm[:ss] AM/PM` with localized month and period.
  static String formatDateTime(DateTime date, {bool includeSeconds = false}) {
    final local = date.toLocal();
    return '${formatDate(local)}, ${formatClock12(local, padHour: true, includeSeconds: includeSeconds)}';
  }

  /// Formats [date] as `MMM d, yyyy, hh:mm AM/PM` using localized month and period.
  static String formatMonthDayYearTime(DateTime date) {
    final local = date.toLocal();
    return '${shortMonth(local.month)} ${local.day}, ${local.year}, ${formatClock12(local, padHour: true)}';
  }

  /// Formats relative age in seconds/minutes/hours/days using localized unit templates.
  static String formatRelativeTime(DateTime timestamp, {bool activeSuffix = true}) {
    final diff = DateTime.now().difference(timestamp.toLocal());
    if (diff.inSeconds < 10) {
      return activeSuffix ? 'tech_just_now_active'.tr : 'just_now'.tr;
    }
    if (diff.inSeconds < 60) {
      return 'tech_secs_ago'.trParams({'n': '${diff.inSeconds}'});
    }
    if (diff.inMinutes < 60) {
      return 'tech_mins_ago'.trParams({'n': '${diff.inMinutes}'});
    }
    if (diff.inHours < 24) {
      return 'tech_hours_ago'.trParams({'n': '${diff.inHours}'});
    }
    return 'tech_days_ago'.trParams({'n': '${diff.inDays}'});
  }

  /// Formats recent notification/sync timestamps: `hh:mm AM/PM`, `Yesterday hh:mm AM/PM`, or `dd MMM yyyy`.
  static String formatRecentDateTime(DateTime timestamp) {
    final local = timestamp.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);
    final timeStr = formatClock12(local, padHour: false);

    final sameDay = local.year == now.year && local.month == now.month && local.day == now.day;
    if (sameDay) return timeStr;

    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday =
        local.year == yesterday.year && local.month == yesterday.month && local.day == yesterday.day;
    if (isYesterday) return '${'yesterday'.tr} $timeStr';

    if (diff.inDays < 7) {
      return '${shortMonth(local.month)} ${local.day}, $timeStr';
    }
    return formatDate(local);
  }

  /// Translates canonical Hardware Configuration dropdown option values while keeping API payload values intact.
  static String displayHardwareOption(String raw) {
    switch (raw) {
      case '5 Minutes':
        return 'tech_opt_5_min'.tr;
      case '15 Minutes':
        return 'tech_opt_15_min'.tr;
      case '30 Minutes':
        return 'tech_opt_30_min'.tr;
      case 'Never':
        return 'tech_opt_never'.tr;
      case 'Full Screen':
        return 'tech_opt_full_screen'.tr;
      case 'Split Screen':
        return 'tech_opt_split_screen'.tr;
      case 'Picture-in-Picture':
        return 'tech_opt_pip'.tr;
      case 'Landscape':
        return 'tech_opt_landscape'.tr;
      case 'Landscape Flipped':
        return 'tech_opt_landscape_flipped'.tr;
      case 'Portrait':
        return 'tech_opt_portrait'.tr;
      case 'Internal Speaker':
        return 'tech_opt_internal_speaker'.tr;
      case 'Vehicle PA System':
        return 'tech_opt_vehicle_pa'.tr;
      case 'Bluetooth Audio DAC':
        return 'tech_opt_bt_dac'.tr;
      case 'Normal Operational Mode':
        return 'tech_opt_normal_power'.tr;
      case 'Eco Battery Saver':
        return 'tech_opt_eco_power'.tr;
      case 'Aggressive Low Power':
        return 'tech_opt_low_power'.tr;
      case 'Wi-Fi':
        return 'tech_opt_wifi'.tr;
      case 'LTE 4G Cellular':
        return 'tech_opt_lte_4g'.tr;
      case 'Ethernet LAN':
        return 'tech_opt_ethernet'.tr;
      default:
        return raw;
    }
  }

  /// Translates canonical GPS Installation dropdown option values while keeping API payload values intact.
  static String displayGpsOption(String raw) {
    switch (raw) {
      case 'Under Dashboard Harness':
        return 'tech_gps_mount_dashboard'.tr;
      case 'Front Windshield Header':
        return 'tech_gps_mount_windshield'.tr;
      case 'Roof Antenna Magnetic Mount':
        return 'tech_gps_mount_roof'.tr;
      case 'Continuous 24V + ACC Ignition Sense':
        return 'tech_gps_pwr_24v'.tr;
      case 'CAN-bus J1939 Connector':
        return 'tech_gps_pwr_can'.tr;
      case 'OBD-II Port Interface':
        return 'tech_gps_pwr_obd'.tr;
      case 'Airtel M2M Corporate SIM (eSIM)':
        return 'tech_gps_sim_airtel'.tr;
      case 'Jio Enterprise IoT SIM':
        return 'tech_gps_sim_jio'.tr;
      case 'Vodafone Idea M2M Multi-Carrier':
        return 'tech_gps_sim_vi'.tr;
      default:
        return raw;
    }
  }

  /// Translates canonical filter tab keys (`All`, `Online`, `Offline`, `Active`, `Inactive`).
  static String displayFilterTab(String raw) {
    switch (raw.toLowerCase()) {
      case 'all':
        return 'all'.tr;
      case 'online':
        return 'online'.tr;
      case 'offline':
        return 'offline'.tr;
      case 'active':
        return 'active'.tr;
      case 'inactive':
        return 'inactive'.tr;
      default:
        return raw;
    }
  }

  /// Translates Diagnostics log tab chips (`ALL`, `GPS`, `HEALTH`, `MQTT`, `DIAGS`).
  static String displayDiagTab(String raw) {
    switch (raw.toUpperCase()) {
      case 'ALL':
        return 'all'.tr.toUpperCase();
      case 'HEALTH':
        return 'tech_diag_tab_health'.tr;
      case 'DIAGS':
        return 'tech_diag_tab_diags'.tr;
      default:
        return raw;
    }
  }

  /// Translates support ticket status strings (`open`, `in_progress`, `resolved`, `closed`).
  static String displayTicketStatus(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'open':
      case 'submitted':
      case 'pending':
        return 'open'.tr;
      case 'in_progress':
      case 'on_site':
        return 'in_progress'.tr;
      case 'resolved':
        return 'resolved'.tr;
      case 'closed':
        return 'closed'.tr;
      default:
        return raw.toUpperCase();
    }
  }

  /// Translates ticket/work-order priority strings (`critical`, `high`, `medium`, `normal`, `low`).
  static String displayPriority(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'critical':
        return 'critical'.tr;
      case 'urgent':
        return 'urgent'.tr;
      case 'high':
        return 'high'.tr;
      case 'medium':
        return 'medium'.tr;
      case 'normal':
        return 'tech_priority_normal'.tr;
      case 'low':
        return 'low'.tr;
      default:
        return raw.toUpperCase();
    }
  }

  /// Translates support ticket category values using the canonical keys.
  static String displayTicketCategory(String raw) {
    switch (raw.trim()) {
      case 'General Hardware':
        return 'cat_support_gen_hw'.tr;
      case 'Display & Screen':
        return 'cat_support_display'.tr;
      case 'CAN-bus & Telematics':
        return 'cat_support_canbus'.tr;
      case 'Firmware & Flashing':
        return 'cat_support_firmware'.tr;
      case 'GPS & GNSS Antenna':
        return 'cat_support_gps'.tr;
      case 'Power Supply & Wiring':
        return 'cat_support_power'.tr;
      case 'Depot Spares & RMA':
        return 'cat_support_spares'.tr;
      case 'Hardware Support':
        return 'hardware_support'.tr;
      case 'Hardware':
        return 'hardware'.tr;
      default:
        return raw;
    }
  }

  /// Translates work-order issue categories (both Driver-reported and Technician-dispatched).
  static String displayWorkOrderCategory(String raw) {
    final trimmed = raw.trim();
    switch (trimmed) {
      case 'Hardware Maintenance':
        return 'cat_hw_maintenance'.tr;
      case 'Display Screen Signal Loss':
        return 'cat_display_loss'.tr;
      case 'GPS Calibration Fault':
        return 'cat_gps_calib'.tr;
      case 'Power Surge & Fuse Tripped':
        return 'cat_power_surge'.tr;
      case 'Edge Box Firmware Crash':
        return 'cat_firmware_crash'.tr;
      case 'Wiring & Harness Damage':
        return 'cat_wiring_damage'.tr;
      case 'Network & SIM Disconnection':
        return 'cat_network_sim'.tr;
      case 'Engine / Mechanical':
        return 'wo_cat_engine_mech'.tr;
      case 'Brakes / Steering':
        return 'wo_cat_brakes_steering'.tr;
      case 'Electrical / Battery':
        return 'wo_cat_electrical_battery'.tr;
      case 'Tyres / Wheels':
      case 'Tires / Suspension':
        return 'wo_cat_tyres_wheels'.tr;
      case 'Body / Exterior Damage':
        return 'wo_cat_body_exterior'.tr;
      case 'Air Conditioning / HVAC':
      case 'HVAC / AC System':
        return 'wo_cat_ac_hvac'.tr;
      case 'GPS / Tracking Device':
        return 'wo_cat_gps_device'.tr;
      case 'Display Screen / Media':
      case 'Fare Validator / Display Unit':
        return 'wo_cat_display_media'.tr;
      case 'Fuel System':
        return 'wo_cat_fuel_system'.tr;
      case 'Lights / Signals':
        return 'wo_cat_lights_signals'.tr;
      case 'Doors / Windows':
        return 'wo_cat_doors_windows'.tr;
      case 'Seats / Interior':
        return 'wo_cat_seats_interior'.tr;
      case 'Other':
      case 'Other General Maintenance':
        return 'wo_cat_other'.tr;
      default:
        return displayTicketCategory(trimmed);
    }
  }

  /// Formats hours & minutes duration using localized `h` and `m` labels.
  static String formatDurationHm(int hours, int mins) {
    if (hours > 0) return '$hours${'tech_unit_h'.tr} $mins${'tech_unit_m'.tr}';
    return '$mins${'tech_unit_m'.tr}';
  }

  /// Translates role strings such as `ROLE-TECHNICIAN` or `TECHNICIAN`.
  static String displayRole(String? rawRole) {
    if (rawRole == null || rawRole.trim().isEmpty) return 'technician'.tr;
    final clean = rawRole.trim().toUpperCase().replaceAll('ROLE-', '').replaceAll('-', '_').replaceAll(' ', '_');
    switch (clean) {
      case 'TECHNICIAN':
        return 'technician'.tr;
      case 'ADMIN':
      case 'SUPER_ADMIN':
        return 'tech_role_admin'.tr;
      case 'DRIVER':
        return 'driver'.tr;
      case 'FLEET_OPERATOR':
        return 'fleet_operator'.tr;
      case 'GOVERNMENT':
        return 'government'.tr;
      case 'ADVERTISER':
        return 'advertiser'.tr;
      case 'FINANCE':
        return 'finance'.tr;
      default:
        return rawRole.replaceAll('ROLE-', '').replaceAll('-', ' ').trim();
    }
  }

  /// Translates connectivity test status tokens.
  static String displayConnectivityStatus(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'healthy':
        return 'healthy'.tr;
      case 'online':
        return 'online'.tr;
      case 'offline':
        return 'offline'.tr;
      case 'degraded':
      case 'degraded / offline':
        return 'degraded_offline'.tr;
      case 'warning':
        return 'warning'.tr;
      case 'critical':
        return 'critical'.tr;
      case 'maintenance':
        return 'maintenance'.tr;
      default:
        return raw;
    }
  }

  /// Translates diagnostic console badge labels.
  static String displayDiagBadge(String raw) {
    switch (raw.trim().toUpperCase()) {
      case 'WS CONNECT':
        return 'tech_badge_ws_connect'.tr;
      case 'TARGET SWITCH':
        return 'tech_badge_target_switch'.tr;
      case 'PING ACK':
        return 'tech_badge_ping_ack'.tr;
      case 'DIAG START':
        return 'tech_badge_diag_start'.tr;
      case 'GPS FIX':
        return 'tech_badge_gps_fix'.tr;
      case 'BROKER ACK':
        return 'tech_badge_broker_ack'.tr;
      case 'HEALTH PKT':
        return 'tech_badge_health_pkt'.tr;
      case 'DIAG COMPLETE':
        return 'tech_badge_diag_complete'.tr;
      case 'REBOOT':
        return 'tech_badge_reboot'.tr;
      default:
        return raw;
    }
  }

  /// Replaces trailing `AM` / `PM` in time strings such as `'06:00 AM'` with localized labels.
  static String formatTime12Text(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return raw;
    final upper = trimmed.toUpperCase();
    if (upper.endsWith(' AM')) {
      return '${trimmed.substring(0, trimmed.length - 3)} ${'am_label'.tr}';
    }
    if (upper.endsWith(' PM')) {
      return '${trimmed.substring(0, trimmed.length - 3)} ${'pm_label'.tr}';
    }
    return raw;
  }

  /// Translates common vehicle type labels (`Non-Sleeper`, `Bus`, `AC Bus`, etc.).
  static String displayVehicleType(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final clean = raw.trim().toLowerCase();
    switch (clean) {
      case 'non-sleeper':
      case 'non sleeper':
        return 'vt_non_sleeper'.tr;
      case '24l sleeper':
        return 'vt_sleeper'.tr;
      case 'sleeper':
        return 'vt_sleeper_plain'.tr;
      case 'mini bus':
        return 'vt_mini_bus'.tr;
      case 'ac bus':
        return 'vt_ac_bus'.tr;
      case 'bus':
        return 'vt_bus'.tr;
      case 'transit bus':
        return 'vt_transit_bus'.tr;
      case 'electric bus':
      case 'ev bus':
        return 'vt_electric_bus'.tr;
      case 'coach':
        return 'vt_coach'.tr;
      default:
        return raw.trim();
    }
  }
}
