import 'package:get/get.dart';

/// Shared localization helpers for Finance dates, clock times, payment methods,
/// status labels, report streams, and Indian States/UTs.
abstract final class FinanceL10n {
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

  /// Formats [date] as `dd MMM yyyy` (or `d MMM yyyy` if [padDay] is false).
  static String formatDate(DateTime date, {bool padDay = true}) {
    final local = date.toLocal();
    final day = padDay ? local.day.toString().padLeft(2, '0') : '${local.day}';
    return '$day ${shortMonth(local.month)} ${local.year}';
  }

  /// Formats [date] as `MMM yyyy`.
  static String formatMonthYear(DateTime date) {
    final local = date.toLocal();
    return '${shortMonth(local.month)} ${local.year}';
  }

  /// Formats [date] as `MMMM yyyy`.
  static String formatFullMonthYear(DateTime date) {
    final local = date.toLocal();
    return '${fullMonth(local.month)} ${local.year}';
  }

  /// Formats clock time in 12-hour format using localized AM/PM labels.
  static String formatClock12(DateTime date, {bool padHour = true}) {
    final local = date.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final hourStr = padHour ? hour12.toString().padLeft(2, '0') : '$hour12';
    final minStr = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'pm_label'.tr : 'am_label'.tr;
    return '$hourStr:$minStr $period';
  }

  /// Formats [date] as `dd MMM yyyy, hh:mm AM/PM`.
  static String formatDateTime(DateTime date, {bool padDay = true, bool padHour = true}) {
    final local = date.toLocal();
    return '${formatDate(local, padDay: padDay)}, ${formatClock12(local, padHour: padHour)}';
  }

  /// Translates payment method identifiers or English method labels into active locale.
  static String displayPaymentMethod(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'upi_manual':
      case 'upi (manual)':
        return 'fin_method_upi_manual'.tr;
      case 'netbanking':
      case 'net banking':
        return 'fin_method_netbanking'.tr;
      case 'bank_transfer':
      case 'bank transfer':
        return 'payment_inst_bank_transfer_label'.tr;
      case 'bank_wire':
      case 'bank wire':
        return 'fin_method_bank_wire'.tr;
      case 'cheque':
        return 'payment_inst_cheque_label'.tr;
      case 'demand_draft':
      case 'demand draft':
        return 'payment_inst_dd_label'.tr;
      case 'cash':
        return 'payment_inst_cash_label'.tr;
      case 'card':
        return 'fin_method_card'.tr;
      case 'other':
        return 'fin_method_other'.tr;
      case 'razorpay':
        return 'Razorpay';
      case 'stripe':
        return 'Stripe';
      case 'upi':
        return 'UPI';
      case 'neft':
        return 'NEFT';
      case 'rtgs':
        return 'RTGS';
      case 'imps':
        return 'IMPS';
      default:
        return raw;
    }
  }

  /// Translates Indian State/UT names while preserving canonical backend strings as dropdown values.
  static String displayStateName(String raw) {
    const keyByState = <String, String>{
      'Andaman and Nicobar Islands': 'state_in_an',
      'Andhra Pradesh': 'state_in_ap',
      'Arunachal Pradesh': 'state_in_ar',
      'Assam': 'state_in_as',
      'Bihar': 'state_in_br',
      'Chandigarh': 'state_in_ch',
      'Chhattisgarh': 'state_in_cg',
      'Dadra and Nagar Haveli and Daman and Diu': 'state_in_dn',
      'Delhi': 'state_in_dl',
      'Goa': 'state_in_ga',
      'Gujarat': 'state_in_gj',
      'Haryana': 'state_in_hr',
      'Himachal Pradesh': 'state_in_hp',
      'Jammu and Kashmir': 'state_in_jk',
      'Jharkhand': 'state_in_jh',
      'Karnataka': 'state_in_ka',
      'Kerala': 'state_in_kl',
      'Ladakh': 'state_in_la',
      'Lakshadweep': 'state_in_ld',
      'Madhya Pradesh': 'state_in_mp',
      'Maharashtra': 'state_in_mh',
      'Manipur': 'state_in_mn',
      'Meghalaya': 'state_in_ml',
      'Mizoram': 'state_in_mz',
      'Nagaland': 'state_in_nl',
      'Odisha': 'state_in_od',
      'Puducherry': 'state_in_py',
      'Punjab': 'state_in_pb',
      'Rajasthan': 'state_in_rj',
      'Sikkim': 'state_in_sk',
      'Tamil Nadu': 'state_in_tn',
      'Telangana': 'state_in_ts',
      'Tripura': 'state_in_tr',
      'Uttar Pradesh': 'state_in_up',
      'Uttarakhand': 'state_in_uk',
      'West Bengal': 'state_in_wb',
    };
    final k = keyByState[raw.trim()];
    return k != null ? k.tr : raw;
  }

  /// Translates reconciliation status strings while leaving raw model equality intact.
  static String displayReconStatus(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'reconciled':
        return 'recon_reconciled_badge'.tr;
      case 'matched':
        return 'matched'.tr;
      case 'discrepancy':
      case 'unmatched':
        return 'discrepancy'.tr;
      default:
        return raw;
    }
  }

  /// Translates report descriptions from canonical report IDs.
  static String displayReportDesc(String reportId, String fallback) {
    switch (reportId) {
      case 'revenue_summary':
        return 'fin_report_desc_all_revenue'.tr;
      case 'subscription_revenue':
        return 'fin_report_desc_subscription'.tr;
      case 'campaign_revenue':
        return 'fin_report_desc_campaign'.tr;
      case 'government_campaign_revenue':
        return 'fin_report_desc_government'.tr;
      default:
        return fallback;
    }
  }

  /// Translates report badge labels.
  static String displayReportBadge(String raw) {
    switch (raw.trim()) {
      case 'All Revenue':
        return 'fin_badge_all_revenue'.tr;
      case 'Subscription':
        return 'fin_badge_subscription'.tr;
      case 'Ad Spend':
        return 'fin_badge_ad_spend'.tr;
      case 'Government':
        return 'payer_government'.tr;
      default:
        return raw;
    }
  }

  /// Translates campaign booking slot types (`exclusive`, `shared`, `rotational`).
  static String displaySlotType(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'exclusive':
        return 'fin_slot_exclusive'.tr;
      case 'shared':
      case 'shared_rotation':
      case 'shared rotation':
      case 'rotational':
        return 'fin_slot_shared'.tr;
      default:
        return raw.replaceAll('_', ' ').capitalizeFirst ?? raw;
    }
  }

  /// Translates subscription billing cycles (`monthly`, `yearly`, `annual`, `quarterly`, `weekly`).
  static String displayBillingCycle(String? raw) {
    final clean = (raw ?? '').toLowerCase().trim();
    if (clean.isEmpty) return 'monthly_cycle'.tr;
    switch (clean) {
      case 'monthly':
        return 'monthly_cycle'.tr;
      case 'yearly':
      case 'annual':
      case 'annually':
        return 'fin_cycle_yearly'.tr;
      case 'quarterly':
        return 'fin_cycle_quarterly'.tr;
      case 'weekly':
        return 'fin_cycle_weekly'.tr;
      default:
        return raw!.replaceAll('_', ' ').capitalizeFirst ?? raw;
    }
  }

  /// Translates payment purpose tokens (`saas_subscription`, `ad_spend`, `psa_spend`, etc.).
  static String displayPaymentPurpose(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'saas_subscription':
      case 'saas subscription':
        return 'purpose_saas_subscription'.tr;
      case 'ad_spend':
      case 'ad spend':
      case 'campaign_payment':
        return 'purpose_ad_spend'.tr;
      case 'psa_spend':
      case 'psa spend':
      case 'government_campaign':
        return 'purpose_psa_spend'.tr;
      case 'payout':
        return 'purpose_payout'.tr;
      case 'wallet_topup':
      case 'wallet top-up':
        return 'purpose_wallet_topup'.tr;
      case 'refund':
        return 'purpose_refund'.tr;
      default:
        return raw.replaceAll('_', ' ').capitalizeFirst ?? raw;
    }
  }

  /// Translates media type tokens (`image`, `video`, `pdf`, `url`).
  static String displayMediaType(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'video':
        return 'fin_media_video'.tr;
      case 'pdf':
        return 'fin_media_pdf'.tr;
      case 'url':
      case 'link':
      case 'web_url':
        return 'fin_media_url'.tr;
      case 'image':
      default:
        return 'fin_media_image'.tr;
    }
  }

  /// Translates trailing storage units (`KB`, `MB`, `GB`) in file size strings.
  static String formatFileSize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == '—') return trimmed;
    final lower = trimmed.toLowerCase();
    if (lower.endsWith(' kb')) {
      return '${trimmed.substring(0, trimmed.length - 3).trim()} ${'unit_kb'.tr}';
    }
    if (lower.endsWith(' mb')) {
      return '${trimmed.substring(0, trimmed.length - 3).trim()} ${'unit_mb'.tr}';
    }
    if (lower.endsWith(' gb')) {
      return '${trimmed.substring(0, trimmed.length - 3).trim()} ${'unit_gb'.tr}';
    }
    return trimmed;
  }

  /// Formats `HH:mm[:ss]` or `hh:mm AM/PM` strings into localized 12-hour clock display.
  static String formatTimeString(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;
    final upper = trimmed.toUpperCase();
    if (upper.endsWith(' AM')) {
      return '${trimmed.substring(0, trimmed.length - 3)} ${'am_label'.tr}';
    }
    if (upper.endsWith(' PM')) {
      return '${trimmed.substring(0, trimmed.length - 3)} ${'pm_label'.tr}';
    }
    final parts = trimmed.split(':');
    if (parts.length >= 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
        final h12 = h % 12 == 0 ? 12 : h % 12;
        final mm = m.toString().padLeft(2, '0');
        final period = h >= 12 ? 'pm_label'.tr : 'am_label'.tr;
        return '$h12:$mm $period';
      }
    }
    return trimmed;
  }
}
