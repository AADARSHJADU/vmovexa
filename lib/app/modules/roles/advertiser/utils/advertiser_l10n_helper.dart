import 'package:get/get.dart';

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

  /// Formats clock time from [date] in 12-hour format using localized AM/PM labels.
  static String formatClock12(DateTime date, {bool padHour = true}) {
    final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final hourStr = padHour ? hour12.toString().padLeft(2, '0') : '$hour12';
    final minuteStr = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'pm_label'.tr : 'am_label'.tr;
    return '$hourStr:$minuteStr $period';
  }

  /// Formats an `HH:mm` string into localized 12-hour time.
  static String formatHhmm12(String hhmm) {
    final parts = hhmm.trim().split(':');
    if (parts.length < 2) return hhmm;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return hhmm;
    final now = DateTime.now();
    return formatClock12(DateTime(now.year, now.month, now.day, h, m));
  }

  /// Formats [date] with localized month + localized clock time.
  static String formatDateTime(DateTime date, {bool includeYear = true}) {
    final local = date.toLocal();
    if (includeYear) {
      return '${formatDate(local)}, ${formatClock12(local, padHour: true)}';
    }
    return '${formatShortDate(local)}, ${formatClock12(local, padHour: false)}';
  }

  /// Maps screen / device / general status strings to localized labels.
  static String activeStatus(String? raw) {
    final norm = (raw ?? '').trim().toLowerCase();
    if (norm == 'active' || norm == 'online' || norm == 'enabled') {
      return 'active_status_label'.tr;
    }
    if (norm == 'inactive' || norm == 'offline' || norm == 'disabled') {
      return 'status_inactive_badge'.tr;
    }
    return scheduleStatus(raw);
  }

  /// Maps raw screen / display types to localized labels.
  static String screenTypeLabel(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'passenger display') {
      return 'passenger_display_fallback'.tr;
    }
    return trimmed;
  }

  /// Maps raw media type values (`video`, `image`, `pdf`, `url`) to localized labels.
  static String mediaType(String? raw) {
    final lower = (raw ?? '').trim().toLowerCase();
    if (lower.contains('video')) return 'video_tab'.tr;
    if (lower.contains('image') || lower.contains('photo')) return 'image_tab'.tr;
    if (lower == 'pdf') return 'gov_campaign_pdf'.tr;
    if (lower == 'url' || lower.contains('stream') || lower.contains('youtube')) {
      return 'gov_campaign_url'.tr;
    }
    if (lower.isEmpty) return 'video_tab'.tr;
    return raw!;
  }

  /// Formats size strings ending in `MB` using the localized `mb_unit` suffix.
  static String mediaSize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith(' MB')) {
      final numPart = trimmed.substring(0, trimmed.length - 3);
      return '$numPart ${'mb_unit'.tr}';
    }
    return trimmed;
  }

  /// Maps canonical campaign type values to localized labels.
  static String campaignType(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return 'commercial_dooh_fallback'.tr;
    switch (trimmed) {
      case 'Brand Awareness':
        return 'type_brand_awareness'.tr;
      case 'Product Promotion':
        return 'type_product_promotion'.tr;
      case 'Event':
        return 'type_event'.tr;
      case 'Offer / Promotion':
        return 'type_offer_promotion'.tr;
      default:
        return trimmed;
    }
  }

  /// Maps canonical campaign objective values to localized labels.
  static String objective(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return 'brand_awareness_obj'.tr;
    switch (trimmed) {
      case 'Increase Brand Awareness':
        return 'obj_increase_awareness'.tr;
      case 'Drive Sales':
        return 'obj_drive_sales'.tr;
      case 'Store Footfall':
        return 'obj_store_footfall'.tr;
      case 'Product Launch':
        return 'obj_product_launch'.tr;
      case 'Lead Generation':
        return 'obj_lead_gen'.tr;
      default:
        return trimmed;
    }
  }

  /// Maps canonical industry/campaign category values to localized labels.
  static String category(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return 'retail_category_fallback'.tr;
    switch (trimmed) {
      case 'Retail':
        return 'cat_retail'.tr;
      case 'Technology':
        return 'cat_technology'.tr;
      case 'Fashion':
        return 'cat_fashion'.tr;
      case 'Automotive':
        return 'cat_automotive'.tr;
      case 'FMCG / Grocery':
        return 'cat_fmcg_grocery'.tr;
      case 'Real Estate':
        return 'cat_real_estate'.tr;
      case 'Entertainment':
        return 'cat_entertainment'.tr;
      case 'Healthcare':
        return 'cat_healthcare'.tr;
      case 'Education':
        return 'cat_education'.tr;
      default:
        return trimmed;
    }
  }

  /// Maps delivery mode (`geofence` / `inventory`) to localized labels.
  static String deliveryMode(String? raw) {
    final norm = (raw ?? '').trim().toLowerCase();
    if (norm == 'geofence') return 'gov_create.geofence'.tr;
    if (norm == 'inventory') return 'adv_delivery_inventory'.tr;
    return (raw ?? '').trim();
  }

  /// Maps rotation priority (`low` / `normal` / `high`) to localized labels.
  static String priority(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'low':
        return 'priority_low_short'.tr;
      case 'high':
        return 'priority_high_short'.tr;
      case 'normal':
        return 'priority_normal_short'.tr;
      default:
        return (raw ?? '').trim();
    }
  }

  /// Maps short weekday codes (`Sun`..`Sat`) to localized short labels.
  static String dayShort(String day) {
    switch (day.trim().toLowerCase()) {
      case 'sun':
      case 'sunday':
        return 'day_sun'.tr;
      case 'mon':
      case 'monday':
        return 'day_mon'.tr;
      case 'tue':
      case 'tuesday':
        return 'day_tue'.tr;
      case 'wed':
      case 'wednesday':
        return 'day_wed'.tr;
      case 'thu':
      case 'thursday':
        return 'day_thu'.tr;
      case 'fri':
      case 'friday':
        return 'day_fri'.tr;
      case 'sat':
      case 'saturday':
        return 'day_sat'.tr;
      default:
        return day;
    }
  }

  /// Maps payment status (`paid` / `unpaid` / `pending`) to localized labels.
  static String paymentStatus(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'paid':
        return 'paid_tab'.tr;
      case 'unpaid':
        return 'unpaid'.tr;
      case 'pending':
        return 'tab_pending'.tr;
      default:
        return scheduleStatus(raw);
    }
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
