import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart' as cm;
import '../../utils/finance_palette.dart';

class SavedBreakdownItem {
  final String key;
  final String label;
  final double amount;
  final String type;

  const SavedBreakdownItem({
    required this.key,
    required this.label,
    required this.amount,
    required this.type,
  });

  bool get isTax =>
      type == 'tax' ||
      RegExp(r'(^|_)(cgst|sgst|igst|cess)($|_)', caseSensitive: false).hasMatch(key);

  bool get isDiscount => type == 'discount' || amount < 0;
}

class SavedPaymentBreakdown {
  final bool available;
  final List<SavedBreakdownItem> items;
  final double? taxableAmount;
  final double? taxAmount;
  final double? totalAmount;

  const SavedPaymentBreakdown({
    this.available = false,
    this.items = const [],
    this.taxableAmount,
    this.taxAmount,
    this.totalAmount,
  });

  static double? toSavedAmount(dynamic value) {
    if (value == null) return null;
    final str = value.toString().replaceAll(',', '').trim();
    if (str.isEmpty) return null;
    final parsed = double.tryParse(str);
    return (parsed != null && parsed.isFinite) ? parsed : null;
  }

  factory SavedPaymentBreakdown.fromRaw(dynamic rawBreakdown) {
    dynamic source = rawBreakdown;
    if (source is String && source.trim().isNotEmpty) {
      try {
        source = jsonDecode(source);
      } catch (_) {
        source = null;
      }
    }

    if (source == null || (source is! Map && source is! List)) {
      return const SavedPaymentBreakdown();
    }

    final dynamic rawItems = source is List
        ? source
        : (source['items'] is List
            ? source['items']
            : (source['price_breakdown'] is List ? source['price_breakdown'] : const []));

    final List<SavedBreakdownItem> items = [];
    if (rawItems is List) {
      for (int i = 0; i < rawItems.length; i++) {
        final item = rawItems[i];
        if (item is! Map) continue;
        final amount = toSavedAmount(item['amount'] ?? item['value']);
        final label = (item['label'] ?? item['name'] ?? item['description'] ?? item['key'] ?? '').toString().trim();
        if (amount == null || label.isEmpty) continue;
        items.add(
          SavedBreakdownItem(
            key: (item['key'] ?? item['code'] ?? item['id'] ?? 'saved-item-$i').toString(),
            label: label,
            amount: amount,
            type: (item['type'] ?? item['category'] ?? '').toString().toLowerCase(),
          ),
        );
      }
    }

    final derivedTaxable = items.where((i) => !i.isTax).fold<double>(0.0, (s, i) => s + i.amount);
    final derivedTax = items.where((i) => i.isTax).fold<double>(0.0, (s, i) => s + i.amount);
    final derivedTotal = items.fold<double>(0.0, (s, i) => s + i.amount);

    final sourceMap = source is Map ? source : const <String, dynamic>{};
    final taxableAmount = toSavedAmount(sourceMap['taxableAmount'] ?? sourceMap['subtotal'] ?? sourceMap['baseAmount']);
    final taxAmount = toSavedAmount(sourceMap['gstAmount'] ?? sourceMap['taxAmount']);
    final totalAmount = toSavedAmount(sourceMap['totalAmount']);

    final available = items.isNotEmpty || taxableAmount != null || taxAmount != null || totalAmount != null;

    return SavedPaymentBreakdown(
      available: available,
      items: items,
      taxableAmount: taxableAmount ?? (items.isNotEmpty ? derivedTaxable : null),
      taxAmount: taxAmount ?? (items.isNotEmpty ? derivedTax : null),
      totalAmount: totalAmount ?? (items.isNotEmpty ? derivedTotal : null),
    );
  }
}

class CampaignMediaAsset {
  final String id;
  final String fileUrl;
  final String mediaType; // 'video', 'image', 'pdf', 'url'
  final int durationSec;
  final String resolution;

  const CampaignMediaAsset({
    required this.id,
    required this.fileUrl,
    required this.mediaType,
    required this.durationSec,
    required this.resolution,
  });

  factory CampaignMediaAsset.fromJson(Map<String, dynamic> json) {
    return CampaignMediaAsset(
      id: json['id']?.toString() ?? '',
      fileUrl: json['file_url']?.toString() ?? json['fileUrl']?.toString() ?? json['url']?.toString() ?? '',
      mediaType: (json['media_type'] ?? json['mediaType'] ?? json['type'] ?? 'image').toString().toLowerCase(),
      durationSec: int.tryParse((json['display_duration_sec'] ?? json['duration_sec'] ?? json['duration'] ?? 15).toString()) ?? 15,
      resolution: json['resolution']?.toString() ?? 'type_standard'.tr,
    );
  }
}

class CampaignPaymentModel {
  final String id;
  final String code;
  final String title;
  final String brandName;
  final String status; // 'live', 'approved', 'completed', 'paused', 'rejected'
  final String paymentStatus; // 'paid', 'pending'
  // Financials (list card summary values — never invent 18% GST)
  final double budget; // List Base / Taxable fallback
  final double taxAmount; // List Tax
  final double totalPayable; // List Total Payable
  // Persisted Detail Billing (strictly nullable when no breakdown is saved)
  final SavedPaymentBreakdown savedBreakdown;
  final bool paymentBreakdownAvailable;
  final double? detailTaxableAmount;
  final double? detailTaxAmount;
  final double? detailTotalPayable;
  final String? paymentMethod;
  final String? paymentToken;
  final String? scheduleStatus;
  final String slotType;
  final int durationPerPlaySec;
  final DateTime? startDate;
  final DateTime? endDate;
  final int durationDays;
  final String broadcastStartTime;
  final String broadcastEndTime;
  final String activeDaysFormatted;
  final String frequency;

  // Customer & Client Profile
  final String clientName;
  final String clientCompany;
  final String clientPhone;
  final String clientEmail;
  final String clientCity;
  final String clientState;
  final String clientAddress;
  final String advertiserCompanyName;
  final String advertiserEmail;

  // Payment Settlement
  final DateTime? paidAt;
  final String paymentCode;
  final String gatewayRef;
  final String collectorName;

  // Media & Independent Advertisement Configurations
  final List<CampaignMediaAsset> media;
  final List<cm.CampaignAdConfigModel> advertisementConfigurations;
  final Map<String, dynamic> rawData;

  const CampaignPaymentModel({
    required this.id,
    required this.code,
    required this.title,
    required this.brandName,
    required this.status,
    required this.paymentStatus,
    required this.budget,
    required this.taxAmount,
    required this.totalPayable,
    this.savedBreakdown = const SavedPaymentBreakdown(),
    this.paymentBreakdownAvailable = false,
    this.detailTaxableAmount,
    this.detailTaxAmount,
    this.detailTotalPayable,
    this.paymentMethod,
    this.paymentToken,
    this.scheduleStatus,
    required this.slotType,
    required this.durationPerPlaySec,
    this.startDate,
    this.endDate,
    required this.durationDays,
    required this.broadcastStartTime,
    required this.broadcastEndTime,
    required this.activeDaysFormatted,
    required this.frequency,
    required this.clientName,
    required this.clientCompany,
    required this.clientPhone,
    required this.clientEmail,
    required this.clientCity,
    required this.clientState,
    required this.clientAddress,
    required this.advertiserCompanyName,
    required this.advertiserEmail,
    this.paidAt,
    required this.paymentCode,
    required this.gatewayRef,
    required this.collectorName,
    required this.media,
    this.advertisementConfigurations = const [],
    required this.rawData,
  });

  factory CampaignPaymentModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString() ?? '';
    final codeStr = json['code']?.toString() ??
        json['campaign_code']?.toString() ??
        (rawId.isNotEmpty ? 'CMP-$rawId' : 'CMP-${DateTime.now().millisecondsSinceEpoch}');

    final titleStr = json['title']?.toString() ??
        json['name']?.toString() ??
        json['campaign_name']?.toString() ??
        'fin_commercial_campaign'.tr;

    final brandStr = json['brand_name']?.toString() ?? json['brand']?.toString() ?? '';
    final statusStr = (json['status'] ?? 'pending').toString().toLowerCase();
    final paymentStatusStr = (json['payment_status'] ?? json['paymentStatus'] ?? 'pending').toString().toLowerCase();

    // Financials: Detail totals strictly use persisted breakdown / saved fields (never invent 18% GST)
    final savedBreakdown = SavedPaymentBreakdown.fromRaw(json['payment_breakdown'] ?? json['paymentBreakdown']);
    final bool breakdownFlag = json['payment_breakdown_available'] == true;
    final double? savedTaxable = savedBreakdown.taxableAmount ?? SavedPaymentBreakdown.toSavedAmount(json['taxable_amount']);
    final double? savedTax = savedBreakdown.taxAmount ?? SavedPaymentBreakdown.toSavedAmount(json['tax_amount']);
    final double? savedTotal = savedBreakdown.totalAmount ?? SavedPaymentBreakdown.toSavedAmount(json['total_payable']);
    final bool hasBreakdown = breakdownFlag || savedBreakdown.available;

    // List card amounts mirror Admin Panel FinanceCampaignPaymentsPage.jsx (budget fallback, GST 0 if absent)
    final double parsedBudget = SavedPaymentBreakdown.toSavedAmount(json['taxable_amount'] ?? json['budget']) ?? 0.0;
    final double parsedTax = SavedPaymentBreakdown.toSavedAmount(json['tax_amount']) ?? 0.0;
    final double parsedTotal = SavedPaymentBreakdown.toSavedAmount(json['total_payable'] ?? json['total_amount'] ?? json['total']) ??
        (parsedBudget + parsedTax);

    // Dates & Schedule
    DateTime? start;
    final rawStart = json['start_date'] ?? json['startDate'];
    if (rawStart != null) start = DateTime.tryParse(rawStart.toString());

    DateTime? end;
    final rawEnd = json['end_date'] ?? json['endDate'];
    if (rawEnd != null) end = DateTime.tryParse(rawEnd.toString());

    int duration = int.tryParse(json['duration_days']?.toString() ?? json['durationDays']?.toString() ?? '1') ?? 1;
    if (duration <= 1 && start != null && end != null) {
      final diff = end.difference(start).inDays + 1;
      if (diff > 0) duration = diff;
    }

    final startT = json['broadcast_start_time']?.toString() ?? '08:00:00';
    final endT = json['broadcast_end_time']?.toString() ?? '22:00:00';

    // Format active days
    String daysStr = 'every_day'.tr;
    final rawDays = json['active_days'] ?? json['activeDays'];
    if (rawDays is List && rawDays.isNotEmpty) {
      daysStr = rawDays.join(', ');
    } else if (rawDays is String && rawDays.trim().isNotEmpty) {
      daysStr = rawDays.trim();
    }

    // Client Profile
    final clientN = json['client_name']?.toString() ?? '';
    final clientC = json['client_company']?.toString() ?? '';
    final clientP = json['client_phone']?.toString() ?? '';
    final clientE = json['client_email']?.toString() ?? '';
    final clientCityStr = json['client_city']?.toString() ?? '';
    final clientStateStr = json['client_state']?.toString() ?? '';
    final clientAddr = json['client_address']?.toString() ?? '';

    // Advertiser
    final adv = json['advertiser'] is Map ? Map<String, dynamic>.from(json['advertiser'] as Map) : null;
    final advComp = adv?['company_name']?.toString() ?? adv?['name']?.toString() ?? '';
    final advEmail = adv?['user'] is Map ? adv!['user']['email']?.toString() ?? '' : adv?['email']?.toString() ?? '';

    // Payment Settlement Info
    DateTime? paidTime;
    final rawPaid = json['paid_at'] ?? json['paidAt'] ?? json['payment']?['paid_at'];
    if (rawPaid != null) paidTime = DateTime.tryParse(rawPaid.toString());

    final pmt = json['payment'] is Map ? Map<String, dynamic>.from(json['payment'] as Map) : null;
    final pmtCode = pmt?['code']?.toString() ?? '';
    final gateRef = pmt?['gateway_ref']?.toString() ?? pmt?['transaction_id']?.toString() ?? '';
    final colName = pmt?['collector'] is Map ? pmt!['collector']['name']?.toString() ?? '' : '';

    // Media
    List<CampaignMediaAsset> mediaList = [];
    final rawMedia = json['media'] ?? json['creatives'] ?? json['media_assets'];
    if (rawMedia is List && rawMedia.isNotEmpty) {
      mediaList = rawMedia
          .whereType<Map>()
          .map((m) => CampaignMediaAsset.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }

    final adConfigs = cm.CampaignAdConfigModel.parseListFromCampaignJson(
      json,
      includeLegacyFallback: false,
    );

    return CampaignPaymentModel(
      id: rawId,
      code: codeStr,
      title: titleStr,
      brandName: brandStr,
      status: statusStr,
      paymentStatus: paymentStatusStr,
      budget: parsedBudget,
      taxAmount: parsedTax,
      totalPayable: parsedTotal,
      savedBreakdown: savedBreakdown,
      paymentBreakdownAvailable: hasBreakdown,
      detailTaxableAmount: savedTaxable,
      detailTaxAmount: savedTax,
      detailTotalPayable: savedTotal,
      paymentMethod: json['payment_method']?.toString() ?? pmt?['method']?.toString(),
      paymentToken: json['payment_token']?.toString() ?? json['token']?.toString(),
      scheduleStatus: json['schedule_status']?.toString(),
      slotType: json['slot_type']?.toString() ?? 'fin_slot_exclusive'.tr,
      durationPerPlaySec: int.tryParse(json['duration_per_play_sec']?.toString() ?? '15') ?? 15,
      startDate: start,
      endDate: end,
      durationDays: duration,
      broadcastStartTime: startT,
      broadcastEndTime: endT,
      activeDaysFormatted: daysStr,
      frequency: json['frequency']?.toString() ?? 'fin_freq_daily_loop'.tr,
      clientName: clientN,
      clientCompany: clientC,
      clientPhone: clientP,
      clientEmail: clientE,
      clientCity: clientCityStr,
      clientState: clientStateStr,
      clientAddress: clientAddr,
      advertiserCompanyName: advComp,
      advertiserEmail: advEmail,
      paidAt: paidTime,
      paymentCode: pmtCode,
      gatewayRef: gateRef,
      collectorName: colName,
      media: mediaList,
      advertisementConfigurations: adConfigs,
      rawData: json,
    );
  }

  bool get isPaid => paymentStatus == 'paid';
  bool get isLive => status == 'live';
  bool get hasSavedDetailTotal => paymentBreakdownAvailable || detailTotalPayable != null;

  /// Top-level media assets not already linked to any advertisement configuration.
  List<CampaignMediaAsset> get unlinkedMedia {
    if (advertisementConfigurations.isEmpty) return media;
    final linkedUrls = <String>{};
    for (final ad in advertisementConfigurations) {
      for (final m in ad.media) {
        final raw = (m.fileUrl ?? '').trim();
        if (raw.isNotEmpty) {
          linkedUrls.add(raw);
          final resolved = ApiConstants.resolveFileUrl(raw);
          if (resolved.isNotEmpty) linkedUrls.add(resolved);
        }
      }
    }
    return media.where((item) {
      final raw = item.fileUrl.trim();
      final resolved = ApiConstants.resolveFileUrl(raw);
      return !linkedUrls.contains(raw) && !linkedUrls.contains(resolved);
    }).toList();
  }

  static String localizedStatusLabel(String status) {
    switch (status.toLowerCase().trim()) {
      case 'pending_approval':
        return 'pending_approval'.tr;
      case 'approved':
        return 'approved'.tr;
      case 'live':
        return 'live'.tr;
      case 'paused':
        return 'status_paused'.tr;
      case 'completed':
        return 'completed'.tr;
      case 'rejected':
        return 'rejected'.tr;
      default:
        return status.replaceAll('_', ' ').capitalize ?? status;
    }
  }

  String get clientDisplayName {
    if (clientName.isNotEmpty) return clientName;
    if (clientCompany.isNotEmpty) return clientCompany;
    if (brandName.isNotEmpty) return brandName;
    if (advertiserCompanyName.isNotEmpty) return advertiserCompanyName;
    return 'client_customer_fallback'.tr;
  }

  Color get statusBadgeColor {
    final p = FinPalette.current;
    switch (status) {
      case 'live':
        return p.green;
      case 'completed':
        return p.textMuted;
      case 'paused':
        return p.amber;
      case 'approved':
        return p.blue;
      case 'rejected':
        return p.red;
      default:
        return p.textSubtle;
    }
  }

  Color get paymentBadgeColor {
    final p = FinPalette.current;
    return isPaid ? p.green : p.amber;
  }
}
