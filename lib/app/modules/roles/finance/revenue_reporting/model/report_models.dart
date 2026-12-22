import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/finance_l10n.dart';

enum ReportFormat { xlsx, pdf, csv }

extension ReportFormatX on ReportFormat {
  String get label {
    switch (this) {
      case ReportFormat.xlsx:
        return 'XLS';
      case ReportFormat.pdf:
        return 'PDF';
      case ReportFormat.csv:
        return 'CSV';
    }
  }

  String get fullLabel {
    switch (this) {
      case ReportFormat.xlsx:
        return 'fin_fmt_excel'.tr;
      case ReportFormat.pdf:
        return 'PDF';
      case ReportFormat.csv:
        return 'fin_fmt_csv'.tr;
    }
  }

  Color get color {
    switch (this) {
      case ReportFormat.xlsx:
        return const Color(0xFF2ECC71);
      case ReportFormat.pdf:
        return const Color(0xFFFF4D4D);
      case ReportFormat.csv:
        return const Color(0xFF3B82F6);
    }
  }

  IconData get icon {
    switch (this) {
      case ReportFormat.xlsx:
        return Icons.grid_on_outlined;
      case ReportFormat.pdf:
        return Icons.picture_as_pdf_outlined;
      case ReportFormat.csv:
        return Icons.table_chart_outlined;
    }
  }
}

/// Report type definition matching Admin Panel 1:1
class ReportTypeOption {
  final String id;
  final String labelKey;
  final String label;
  final String desc;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String badge;

  const ReportTypeOption({
    required this.id,
    required this.labelKey,
    required this.label,
    required this.desc,
    required this.icon,
    required this.color,
    required this.bgColor,
    this.badge = '',
  });
}

/// Live Period Invoice Model matching Admin Panel reportSummary.invoices
class LiveInvoiceItem {
  final String id;
  final String code;
  final String customerName;
  final String payerType; // tenant, advertiser, government
  final String type; // saas_subscription, ad_spend, psa_spend
  final double subtotal;
  final double cgstAmount;
  final double sgstAmount;
  final double igstAmount;
  final double cessAmount;
  final double otherStatutoryTaxAmount;
  final double taxAmount;
  final double total;
  final String status; // paid, issued, overdue, draft
  final String issuedAt;
  final String dueAt;
  final String paidAt;
  final String gstin;
  final String billingAddress;
  final String poReference;
  final String placeOfSupply;
  final String currency;
  final String gstType;
  final List<Map<String, dynamic>> items;

  LiveInvoiceItem({
    required this.id,
    required this.code,
    required this.customerName,
    required this.payerType,
    required this.type,
    required this.subtotal,
    required this.cgstAmount,
    required this.sgstAmount,
    required this.igstAmount,
    this.cessAmount = 0.0,
    this.otherStatutoryTaxAmount = 0.0,
    required this.taxAmount,
    required this.total,
    required this.status,
    required this.issuedAt,
    required this.dueAt,
    this.paidAt = '',
    this.gstin = '',
    this.billingAddress = '',
    this.poReference = '',
    this.placeOfSupply = '',
    this.currency = 'INR',
    this.gstType = '',
    this.items = const [],
  });

  factory LiveInvoiceItem.fromJson(Map<String, dynamic> json) {
    final rawSubtotal = json['subtotal'] ?? json['taxableSubtotal'] ?? 0;
    final rawTotal = json['total'] ?? json['grossTotal'] ?? json['amount'] ?? 0;
    final rawTax = json['taxAmount'] ?? json['tax_amount'] ?? json['gstAmount'] ?? 0;
    final rawCgst = json['cgstAmount'] ?? json['cgst_amount'] ?? 0;
    final rawSgst = json['sgstAmount'] ?? json['sgst_amount'] ?? 0;
    final rawIgst = json['igstAmount'] ?? json['igst_amount'] ?? 0;
    final rawCess = json['cessAmount'] ?? json['cess_amount'] ?? json['cess'] ?? 0;
    final rawOtherTax = json['otherStatutoryTaxAmount'] ?? json['other_statutory_tax_amount'] ?? json['otherStatutoryTax'] ?? 0;

    List<Map<String, dynamic>> parsedItems = [];
    if (json['items'] is List) {
      parsedItems = (json['items'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return LiveInvoiceItem(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      code: (json['code'] ?? json['invoiceCode'] ?? json['invoiceNumber'] ?? '—').toString(),
      customerName: (json['customerName'] ?? json['clientName'] ?? json['customer']?['name'] ?? json['payer']?['name'] ?? '—').toString(),
      payerType: (json['payerType'] ?? json['payer_type'] ?? 'tenant').toString().toLowerCase(),
      type: (json['type'] ?? json['billingType'] ?? json['stream'] ?? 'saas_subscription').toString().toLowerCase(),
      subtotal: double.tryParse(rawSubtotal.toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0,
      cgstAmount: double.tryParse(rawCgst.toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0,
      sgstAmount: double.tryParse(rawSgst.toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0,
      igstAmount: double.tryParse(rawIgst.toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0,
      cessAmount: double.tryParse(rawCess.toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0,
      otherStatutoryTaxAmount: double.tryParse(rawOtherTax.toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0,
      taxAmount: double.tryParse(rawTax.toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0,
      total: double.tryParse(rawTotal.toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0,
      status: (json['status'] ?? 'issued').toString().toLowerCase(),
      issuedAt: (json['issuedAt'] ?? json['issued_at'] ?? json['date'] ?? '').toString(),
      dueAt: (json['dueAt'] ?? json['due_at'] ?? '').toString(),
      paidAt: (json['paidAt'] ?? json['paid_at'] ?? '').toString(),
      gstin: (json['gstin'] ?? '').toString(),
      billingAddress: (json['billingAddress'] ?? json['billing_address'] ?? '').toString(),
      poReference: (json['poReference'] ?? json['po_reference'] ?? '').toString(),
      placeOfSupply: (json['placeOfSupply'] ?? json['place_of_supply'] ?? '').toString(),
      currency: (json['currency'] ?? 'INR').toString(),
      gstType: (json['gstType'] ?? json['gst_type'] ?? '').toString(),
      items: parsedItems,
    );
  }

  String get formattedPayerType {
    switch (payerType.toLowerCase()) {
      case 'tenant':
        return 'payer_tenant_admin'.tr;
      case 'advertiser':
        return 'payer_advertiser'.tr;
      case 'government':
        return 'payer_government'.tr;
      default:
        return payerType.replaceAll('_', ' ');
    }
  }

  String get formattedBillingStream {
    switch (type.toLowerCase()) {
      case 'saas_subscription':
        return 'purpose_saas_subscription'.tr;
      case 'ad_spend':
        return 'purpose_ad_spend'.tr;
      case 'psa_spend':
        return 'fin_stream_gov_psa'.tr;
      default:
        return type.replaceAll('_', ' ');
    }
  }

  String get formattedStatusLabel {
    switch (status.toLowerCase()) {
      case 'paid':
        return 'paid'.tr;
      case 'issued':
        return 'unpaid'.tr;
      case 'overdue':
        return 'overdue'.tr;
      case 'draft':
        return 'status_draft'.tr;
      default:
        return status.replaceAll('_', ' ');
    }
  }
}

/// Recent / Archived report item model matching Admin Panel 1:1
class RecentReport {
  final String id;
  final String title;
  final String period;
  final String dateText;
  final ReportFormat format;
  final String fileSizeText;
  final String? content;
  final String reportType;
  final String badge;
  final String? fileUrl;
  final double totalBilled;
  final double pendingDues;
  final double totalRevenue;
  final double subRevenue;
  final double campaignRevenue;
  final double governmentRevenue;
  final double taxTotal;
  final double cessTotal;
  final double otherStatutoryTaxTotal;
  final int activeSubs;
  final int activeCampaigns;
  final int? invoiceCount;
  final String status;
  final Map<String, dynamic> summary;

  RecentReport({
    required this.id,
    required this.title,
    required this.period,
    required this.dateText,
    required this.format,
    required this.fileSizeText,
    this.content,
    this.reportType = 'revenue_summary',
    this.badge = 'All Revenue',
    this.fileUrl,
    this.totalBilled = 0.0,
    this.pendingDues = 0.0,
    this.totalRevenue = 0.0,
    this.subRevenue = 0.0,
    this.campaignRevenue = 0.0,
    this.governmentRevenue = 0.0,
    this.taxTotal = 0.0,
    this.cessTotal = 0.0,
    this.otherStatutoryTaxTotal = 0.0,
    this.activeSubs = 0,
    this.activeCampaigns = 0,
    this.invoiceCount,
    this.status = 'ready',
    this.summary = const {},
  });

  factory RecentReport.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['_id'] ?? 'REP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}').toString();

    // Parse params if nested
    Map<String, dynamic> params = {};
    if (json['params'] is Map) {
      params = Map<String, dynamic>.from(json['params']);
    } else if (json['params'] is String && (json['params'] as String).trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(json['params'] as String);
        if (decoded is Map) params = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }

    final repType = (params['reportType'] ?? json['report_type'] ?? json['reportType'] ?? 'revenue_summary').toString();
    final period = (params['period'] ?? json['period'] ?? (params['startDate'] != null && params['endDate'] != null ? '${params['startDate']} → ${params['endDate']}' : '—')).toString();
    final dateText = json['created_at'] != null
        ? json['created_at'].toString().split('T').first
        : (json['generatedOn'] ?? json['dateText'] ?? '—').toString();
    final rawSizeText = (json['file_size'] ?? json['fileSize'] ?? json['fileSizeText'] ?? '—').toString();
    final fileSizeText = FinanceL10n.formatFileSize(rawSizeText);
    final content = json['content']?.toString();
    final fileUrl = json['file_url']?.toString();
    final status = (json['status'] ?? 'ready').toString();

    // Determine badge and title from repType matching Admin Panel
    String badge = 'All Revenue';
    String defaultTitle = 'fin_ledger_all_revenue'.tr;
    if (repType == 'subscription_revenue') {
      badge = 'Subscription';
      defaultTitle = 'fin_ledger_saas_mrr'.tr;
    } else if (repType == 'campaign_revenue') {
      badge = 'Ad Spend';
      defaultTitle = 'fin_ledger_campaign_ad'.tr;
    } else if (repType == 'government_campaign_revenue') {
      badge = 'Government';
      defaultTitle = 'fin_ledger_gov_campaign'.tr;
    }

    final title = (params['title'] ?? json['title'] ?? json['name'] ?? defaultTitle).toString();

    // Summary sub-object or top level
    Map<String, dynamic> summaryMap = {};
    if (json['summary'] is Map) {
      summaryMap = Map<String, dynamic>.from(json['summary']);
    } else if (json['summary'] is String && (json['summary'] as String).trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(json['summary'] as String);
        if (decoded is Map) summaryMap = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    } else {
      summaryMap = json;
    }
    final totalBilled = double.tryParse((summaryMap['totalBilled'] ?? summaryMap['total_billed'] ?? 0).toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0;
    final pendingDues = double.tryParse((summaryMap['pendingDues'] ?? summaryMap['pending_dues'] ?? 0).toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0;
    final totalRevenue = double.tryParse((summaryMap['totalRevenue'] ?? summaryMap['total_revenue'] ?? 0).toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0;
    final subRevenue = double.tryParse((summaryMap['subRevenue'] ?? summaryMap['sub_revenue'] ?? 0).toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0;
    final campaignRevenue = double.tryParse((summaryMap['campaignRevenue'] ?? summaryMap['campaign_revenue'] ?? 0).toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0;
    final governmentRevenue = double.tryParse((summaryMap['governmentRevenue'] ?? summaryMap['government_revenue'] ?? 0).toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0;
    final taxTotal = double.tryParse((summaryMap['taxTotal'] ?? summaryMap['tax_total'] ?? 0).toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0;
    final cessTotal = double.tryParse((summaryMap['cessTotal'] ?? summaryMap['cess_total'] ?? 0).toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0;
    final otherStatutoryTaxTotal = double.tryParse((summaryMap['otherStatutoryTaxTotal'] ?? summaryMap['other_statutory_tax_total'] ?? 0).toString().replaceAll(',', '').replaceAll('₹', '')) ?? 0.0;
    final activeSubs = int.tryParse((summaryMap['activeSubs'] ?? summaryMap['active_subscriptions'] ?? 0).toString()) ?? 0;
    final activeCampaigns = int.tryParse((summaryMap['activeCampaigns'] ?? summaryMap['active_campaigns'] ?? 0).toString()) ?? 0;

    int? invCount;
    if (summaryMap['invoiceCount'] != null) {
      invCount = int.tryParse(summaryMap['invoiceCount'].toString());
    } else if (summaryMap['invoices'] is List) {
      invCount = (summaryMap['invoices'] as List).length;
    }

    final reportFormat = (fileUrl != null && fileUrl.toLowerCase().endsWith('.xlsx'))
        ? ReportFormat.xlsx
        : ReportFormat.csv;

    return RecentReport(
      id: id,
      title: title,
      period: period,
      dateText: dateText,
      format: reportFormat,
      fileSizeText: fileSizeText,
      content: content,
      reportType: repType,
      badge: badge,
      fileUrl: fileUrl,
      totalBilled: totalBilled > 0 ? totalBilled : totalRevenue,
      pendingDues: pendingDues,
      totalRevenue: totalRevenue,
      subRevenue: subRevenue,
      campaignRevenue: campaignRevenue,
      governmentRevenue: governmentRevenue,
      taxTotal: taxTotal,
      cessTotal: cessTotal,
      otherStatutoryTaxTotal: otherStatutoryTaxTotal,
      activeSubs: activeSubs,
      activeCampaigns: activeCampaigns,
      invoiceCount: invCount,
      status: status,
      summary: summaryMap,
    );
  }
}
