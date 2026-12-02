import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Shared localization helpers for Advertiser dates, media types, payment methods, and statuses.
abstract final class AdvertiserL10n {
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

  /// Formats [date] as `MMM d` using localized month names.
  static String formatShortDate(DateTime date) {
    return '${shortMonth(date.month)} ${date.day}';
  }

  /// Formats [date] with localized month + clock time (`hh:mm a` or `h:mm a`).
  static String formatDateTime(DateTime date, {bool includeYear = true}) {
    final local = date.toLocal();
    if (includeYear) {
      return '${formatDate(local)}, ${DateFormat('hh:mm a').format(local)}';
    }
    return '${formatShortDate(local)}, ${DateFormat('h:mm a').format(local)}';
  }

  /// Maps raw media type values (`video`, `image`, `pdf`, `url`) to localized labels.
  static String mediaType(String? raw) {
    final lower = (raw ?? '').trim().toLowerCase();
    if (lower.contains('video')) return 'video_tab'.tr;
    if (lower.contains('image') || lower.contains('photo')) return 'image_tab'.tr;
    if (lower == 'pdf') return 'PDF';
    if (lower == 'url' || lower.contains('stream') || lower.contains('youtube')) return 'URL';
    if (lower.isEmpty) return 'video_tab'.tr;
    return raw!;
  }

  /// Maps raw offline payment method keys to localized labels.
  static String offlineMethod(String? raw) {
    final norm = (raw ?? '').trim().toLowerCase().replaceAll(' ', '_');
    switch (norm) {
      case 'cheque':
        return 'payment_inst_cheque_label'.tr;
      case 'dd':
      case 'demand_draft':
        return 'payment_inst_dd_label'.tr;
      case 'neft':
        return 'payment_inst_neft_label'.tr;
      case 'rtgs':
        return 'payment_inst_rtgs_label'.tr;
      case 'imps':
        return 'payment_inst_imps_label'.tr;
      case 'upi':
        return 'payment_inst_upi_label'.tr;
      case 'bank_transfer':
      case 'banktransfer':
        return 'payment_inst_bank_transfer_label'.tr;
      case 'cash':
        return 'payment_inst_cash_label'.tr;
      case 'other':
      case 'treasury':
      case 'sanction':
        return 'payment_inst_treasury_label'.tr;
      case '':
        return 'manual_instrument'.tr;
      default:
        return raw!;
    }
  }

  /// Maps campaign schedule/delivery status values to localized labels.
  static String scheduleStatus(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'awaiting_clearance'.tr;
    switch (raw.trim().toLowerCase().replaceAll(' ', '_')) {
      case 'live':
      case 'running':
        return 'live_status'.tr;
      case 'active':
        return 'active_status_label'.tr;
      case 'scheduled':
        return 'status_scheduled'.tr;
      case 'approved':
        return 'status_approved'.tr;
      case 'paused':
        return 'status_paused'.tr;
      case 'completed':
        return 'status_completed'.tr;
      case 'draft':
        return 'draft'.tr;
      case 'pending':
      case 'pending_approval':
        return 'status_under_review'.tr;
      case 'rejected':
        return 'status_rejected'.tr;
      case 'awaiting_clearance':
      case 'awaiting_payment':
        return 'awaiting_clearance'.tr;
      default:
        return raw;
    }
  }
}
