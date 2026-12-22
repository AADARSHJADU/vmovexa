import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Status of an invoice, drives badge color + summary counts.
enum InvoiceStatus { paid, pending, overdue, cancelled }

extension InvoiceStatusX on InvoiceStatus {
  String get label {
    switch (this) {
      case InvoiceStatus.paid:
        return 'paid'.tr;
      case InvoiceStatus.pending:
        return 'unpaid'.tr;
      case InvoiceStatus.overdue:
        return 'overdue'.tr;
      case InvoiceStatus.cancelled:
        return 'cancelled'.tr;
    }
  }

  Color get color {
    switch (this) {
      case InvoiceStatus.paid:
        return const Color(0xFF10B981); // green
      case InvoiceStatus.pending:
        return const Color(0xFFF59E0B); // amber
      case InvoiceStatus.overdue:
        return const Color(0xFFEF4444); // red
      case InvoiceStatus.cancelled:
        return const Color(0xFF94A3B8); // slate
    }
  }

  Color get bgColor {
    switch (this) {
      case InvoiceStatus.paid:
        return const Color(0x1F10B981);
      case InvoiceStatus.pending:
        return const Color(0x1FF59E0B);
      case InvoiceStatus.overdue:
        return const Color(0x1FEF4444);
      case InvoiceStatus.cancelled:
        return const Color(0x1F94A3B8);
    }
  }

  Color get borderColor {
    switch (this) {
      case InvoiceStatus.paid:
        return const Color(0x4D10B981);
      case InvoiceStatus.pending:
        return const Color(0x4DF59E0B);
      case InvoiceStatus.overdue:
        return const Color(0x4DEF4444);
      case InvoiceStatus.cancelled:
        return const Color(0x4D94A3B8);
    }
  }

  IconData get icon {
    switch (this) {
      case InvoiceStatus.paid:
        return Icons.check_circle;
      case InvoiceStatus.pending:
        return Icons.access_time_rounded;
      case InvoiceStatus.overdue:
        return Icons.cancel;
      case InvoiceStatus.cancelled:
        return Icons.block_rounded;
    }
  }
}

class InvoiceLineItem {
  final String description;
  final String hsn;
  final int qty;
  final double rate;
  final double amount;

  const InvoiceLineItem({
    required this.description,
    required this.hsn,
    required this.qty,
    required this.rate,
    required this.amount,
  });

  factory InvoiceLineItem.fromJson(Map<String, dynamic> json) {
    return InvoiceLineItem(
      description: json['description']?.toString() ?? 'fin_service_item'.tr,
      hsn: json['hsn']?.toString() ?? json['sac']?.toString() ?? '997331',
      qty: int.tryParse(json['qty']?.toString() ?? json['quantity']?.toString() ?? '1') ?? 1,
      rate: double.tryParse((json['rate'] ?? json['price'] ?? json['amount'] ?? 0).toString().replaceAll(',', '')) ?? 0.0,
      amount: double.tryParse((json['amount'] ?? json['total'] ?? 0).toString().replaceAll(',', '')) ?? 0.0,
    );
  }
}

class InvoiceModel {
  final String id; // DB primary identifier e.g. "1" or UUID
  final String code; // Display code e.g. "INV-2026-000156"
  final String company;
  final String type; // 'ad_spend', 'saas_subscription', 'standard'
  final DateTime invoiceDate;
  final DateTime? dueDate;
  final DateTime? paidAt;
  final double amount; // Total Amount (Inc. GST)
  final double subtotal; // Taxable Subtotal
  final double taxAmount; // Total GST
  final double cgstAmount;
  final double sgstAmount;
  final double igstAmount;
  final double cessAmount;
  final double otherStatutoryTaxAmount;
  final InvoiceStatus status;
  final String rawStatus;
  final String gstin;
  final String billingAddress;
  final String placeOfSupply;
  final String poReference;
  final List<InvoiceLineItem> items;
  final Map<String, dynamic> rawData;

  const InvoiceModel({
    required this.id,
    required this.code,
    required this.company,
    required this.type,
    required this.invoiceDate,
    this.dueDate,
    this.paidAt,
    required this.amount,
    required this.subtotal,
    required this.taxAmount,
    required this.cgstAmount,
    required this.sgstAmount,
    required this.igstAmount,
    this.cessAmount = 0.0,
    this.otherStatutoryTaxAmount = 0.0,
    required this.status,
    required this.rawStatus,
    required this.gstin,
    required this.billingAddress,
    required this.placeOfSupply,
    required this.poReference,
    required this.items,
    required this.rawData,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString() ?? '';
    final codeStr = json['code']?.toString() ??
        json['invoice_number']?.toString() ??
        (rawId.isNotEmpty ? (rawId.startsWith('INV-') ? rawId : 'INV-$rawId') : 'INV-${DateTime.now().millisecondsSinceEpoch}');

    // Dates
    DateTime parsedDate = DateTime.now();
    final dateRaw = json['issued_at'] ?? json['issue_date'] ?? json['created_at'] ?? json['invoiceDate'];
    if (dateRaw != null) {
      parsedDate = DateTime.tryParse(dateRaw.toString()) ?? DateTime.now();
    }

    DateTime? parsedDue;
    final dueRaw = json['due_at'] ?? json['due_date'] ?? json['dueDate'];
    if (dueRaw != null) {
      parsedDue = DateTime.tryParse(dueRaw.toString());
    }

    DateTime? parsedPaid;
    final paidRaw = json['paid_at'] ?? json['paidAt'];
    if (paidRaw != null) {
      parsedPaid = DateTime.tryParse(paidRaw.toString());
    }

    // Status
    final statusStr = (json['status'] ?? 'pending').toString().toLowerCase();
    InvoiceStatus parsedStatus = InvoiceStatus.pending;
    if (statusStr == 'paid') {
      parsedStatus = InvoiceStatus.paid;
    } else if (statusStr == 'overdue') {
      parsedStatus = InvoiceStatus.overdue;
    } else if (statusStr == 'cancelled' || statusStr == 'canceled') {
      parsedStatus = InvoiceStatus.cancelled;
    } else {
      parsedStatus = InvoiceStatus.pending;
    }

    // Amounts: Prioritize `total` (Total Inc. GST) over subtotal
    final parsedTotal = double.tryParse((json['total'] ??
            json['total_amount'] ??
            json['grand_total'] ??
            json['amount'] ??
            json['subtotal'] ??
            0)
        .toString()
        .replaceAll(',', '')) ??
        0.0;

    final parsedSubtotal = double.tryParse((json['subtotal'] ??
            json['taxable_value'] ??
            json['taxable_amount'] ??
            parsedTotal)
        .toString()
        .replaceAll(',', '')) ??
        0.0;

    final parsedTax = double.tryParse((json['tax_amount'] ??
            json['tax'] ??
            json['gst_amount'] ??
            (parsedTotal > parsedSubtotal ? (parsedTotal - parsedSubtotal) : 0))
        .toString()
        .replaceAll(',', '')) ??
        0.0;

    final parsedCgst = double.tryParse((json['cgst_amount'] ?? json['cgst'] ?? 0).toString().replaceAll(',', '')) ?? 0.0;
    final parsedSgst = double.tryParse((json['sgst_amount'] ?? json['sgst'] ?? 0).toString().replaceAll(',', '')) ?? 0.0;
    final parsedIgst = double.tryParse((json['igst_amount'] ?? json['igst'] ?? 0).toString().replaceAll(',', '')) ?? 0.0;
    final parsedCess = double.tryParse((json['cess_amount'] ?? json['cessAmount'] ?? json['cess'] ?? 0).toString().replaceAll(',', '')) ?? 0.0;
    final parsedOtherTax = double.tryParse((json['other_statutory_tax_amount'] ?? json['otherStatutoryTaxAmount'] ?? json['otherStatutoryTax'] ?? 0).toString().replaceAll(',', '')) ?? 0.0;

    // Organization / customer resolution
    final org = json['organization'] is Map ? Map<String, dynamic>.from(json['organization'] as Map) : null;
    final customerName = json['customer_name']?.toString() ??
        org?['name']?.toString() ??
        json['billing_name']?.toString() ??
        json['company']?.toString() ??
        'fin_client_entity'.tr;

    final gstin = json['gstin']?.toString() ?? org?['gstin']?.toString() ?? '';
    final billingAddress = json['billing_address']?.toString() ??
        org?['office_address']?.toString() ??
        org?['address']?.toString() ??
        '';

    final placeOfSupply = json['place_of_supply']?.toString() ?? org?['state']?.toString() ?? '';
    final poRef = json['po_reference']?.toString() ?? json['poReference']?.toString() ?? '';
    final typeStr = json['type']?.toString() ?? 'standard';

    // Parse items
    List<InvoiceLineItem> lineItems = [];
    final rawItems = json['items'] ?? json['InvoiceItems'];
    if (rawItems is List && rawItems.isNotEmpty) {
      lineItems = rawItems
          .whereType<Map>()
          .map((item) => InvoiceLineItem.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    if (lineItems.isEmpty) {
      lineItems.add(InvoiceLineItem(
        description: poRef.isNotEmpty
            ? 'fin_saas_sub_po_ref'.trParams({'ref': poRef})
            : (typeStr == 'ad_spend' ? 'fin_transit_dooh_desc'.tr : 'fin_saas_sub_plan_desc'.tr),
        hsn: typeStr == 'ad_spend' ? '998363' : '997331',
        qty: 1,
        rate: parsedSubtotal > 0 ? parsedSubtotal : parsedTotal,
        amount: parsedSubtotal > 0 ? parsedSubtotal : parsedTotal,
      ));
    }

    return InvoiceModel(
      id: rawId.isNotEmpty ? rawId : codeStr,
      code: codeStr,
      company: customerName,
      type: typeStr,
      invoiceDate: parsedDate,
      dueDate: parsedDue,
      paidAt: parsedPaid,
      amount: parsedTotal,
      subtotal: parsedSubtotal,
      taxAmount: parsedTax,
      cgstAmount: parsedCgst,
      sgstAmount: parsedSgst,
      igstAmount: parsedIgst,
      cessAmount: parsedCess,
      otherStatutoryTaxAmount: parsedOtherTax,
      status: parsedStatus,
      rawStatus: statusStr,
      gstin: gstin,
      billingAddress: billingAddress,
      placeOfSupply: placeOfSupply,
      poReference: poRef,
      items: lineItems,
      rawData: json,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'company': company,
        'type': type,
        'invoiceDate': invoiceDate.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'paidAt': paidAt?.toIso8601String(),
        'amount': amount,
        'subtotal': subtotal,
        'taxAmount': taxAmount,
        'status': status.name,
      };

  String get typeDisplay {
    if (type == 'ad_spend') return 'type_ad_campaign'.tr;
    if (type == 'saas_subscription') return 'type_saas_subscription'.tr;
    if (type == 'psa_spend') return 'type_psa_spend'.tr;
    return type.isNotEmpty ? type.replaceAll('_', ' ').toUpperCase() : 'type_standard'.tr;
  }

  String get categoryDisplay {
    if (type == 'ad_spend') return 'cat_transit_ad'.tr;
    if (type == 'psa_spend') return 'cat_gov_psa'.tr;
    if (type == 'saas_subscription') return 'cat_fleet_saas'.tr;
    if (type == 'payout') return 'cat_platform_payout'.tr;
    return 'cat_platform_billing'.tr;
  }
}

/// Helper function to convert numeric amount to Indian currency words
String amountInWords(double num) {
  final n = num.round();
  if (n <= 0) return 'fin_num_zero_rupees_only'.tr;
  const aKeys = [
    '', 'fin_num_1', 'fin_num_2', 'fin_num_3', 'fin_num_4', 'fin_num_5',
    'fin_num_6', 'fin_num_7', 'fin_num_8', 'fin_num_9', 'fin_num_10',
    'fin_num_11', 'fin_num_12', 'fin_num_13', 'fin_num_14', 'fin_num_15',
    'fin_num_16', 'fin_num_17', 'fin_num_18', 'fin_num_19',
  ];
  const bKeys = [
    '', '', 'fin_num_20', 'fin_num_30', 'fin_num_40', 'fin_num_50',
    'fin_num_60', 'fin_num_70', 'fin_num_80', 'fin_num_90',
  ];

  String inWords(int val) {
    if (val <= 0) return '';
    if (val < 20) return aKeys[val].tr;
    if (val < 100) {
      return '${bKeys[val ~/ 10].tr}${val % 10 != 0 ? ' ${aKeys[val % 10].tr}' : ''}';
    }
    if (val < 1000) {
      return '${aKeys[val ~/ 100].tr} ${'fin_num_hundred'.tr}${val % 100 != 0 ? ' ${'fin_num_and'.tr} ${inWords(val % 100)}' : ''}';
    }
    if (val < 100000) {
      return '${inWords(val ~/ 1000)} ${'fin_num_thousand'.tr}${val % 1000 != 0 ? ' ${inWords(val % 1000)}' : ''}';
    }
    if (val < 10000000) {
      return '${inWords(val ~/ 100000)} ${'fin_num_lakh'.tr}${val % 100000 != 0 ? ' ${inWords(val % 100000)}' : ''}';
    }
    return '${inWords(val ~/ 10000000)} ${'fin_num_crore'.tr}${val % 10000000 != 0 ? ' ${inWords(val % 10000000)}' : ''}';
  }

  return '${inWords(n).trim()} ${'fin_num_rupees_only'.tr}';
}
