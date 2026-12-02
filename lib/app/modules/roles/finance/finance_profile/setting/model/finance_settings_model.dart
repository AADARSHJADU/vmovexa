import 'dart:convert';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';

/// Enterprise Finance Settings Model matching Admin Panel FinanceAccountSettingsPage.jsx 1:1
class FinanceSettingsModel {
  // Tab 1: Corporate Info
  final String companyName;
  final String tradeName;
  final String gstin;
  final String pan;
  final String email;
  final String phone;
  final String website;
  final String address;

  // Tab 2: Banking Details
  final String bankName;
  final String accountName;
  final String accountNumber;
  final String ifscCode;
  final String branch;
  final String upiId;

  // Tab 3: Terms & Logo
  final String logoUrl;
  final String termsAndConditions;
  final String footerNote;

  // Tab 4: Signatory Profile
  final String signatoryName;
  final String signatoryDesignation;
  final String signatoryEmpId;
  final String signatoryEmail;
  final String signatoryPhone;
  final String signatorySignatureUrl;
  final String signatorySealUrl;

  FinanceSettingsModel({
    required this.companyName,
    required this.tradeName,
    required this.gstin,
    required this.pan,
    required this.email,
    required this.phone,
    required this.website,
    required this.address,
    required this.bankName,
    required this.accountName,
    required this.accountNumber,
    required this.ifscCode,
    required this.branch,
    required this.upiId,
    required this.logoUrl,
    required this.termsAndConditions,
    required this.footerNote,
    required this.signatoryName,
    required this.signatoryDesignation,
    required this.signatoryEmpId,
    required this.signatoryEmail,
    required this.signatoryPhone,
    required this.signatorySignatureUrl,
    required this.signatorySealUrl,
  });

  factory FinanceSettingsModel.defaults() {
    dynamic user;
    try {
      if (Get.isRegistered<StorageService>()) {
        user = StorageService.to.getUser();
      }
    } catch (_) {}

    final uName = user?.name?.toString() ?? '';
    final uEmail = user?.email?.toString() ?? '';
    final uPhone = user?.phone?.toString() ?? '';
    final uRole = user?.displayRole?.toString() ?? 'Finance Officer';
    final uCode = user?.enrollmentNo?.toString() ?? user?.code?.toString() ?? '';
    final uOrg = user?.companyName?.toString() ?? user?.organization?.name?.toString() ?? 'VMOVEXA';
    final uAddr = user?.organization?.officeAddress?.toString() ?? user?.officeAddress?.toString() ?? '';
    final uGstin = user?.advertiser?['gstin']?.toString() ?? '';
    final uBranch = user?.branch?.toString() ?? '';

    return FinanceSettingsModel(
      companyName: uOrg.isNotEmpty ? uOrg : 'VMOVEXA PRIVATE LIMITED',
      tradeName: uOrg,
      gstin: uGstin,
      pan: '',
      email: uEmail,
      phone: uPhone,
      website: 'https://vmovexa.com',
      address: uAddr,
      bankName: '',
      accountName: uOrg,
      accountNumber: '',
      ifscCode: '',
      branch: uBranch,
      upiId: '',
      logoUrl: user?.avatarUrl?.toString() ?? '',
      termsAndConditions: '1. Payment is due within 15 days of invoice issue date.\n'
          '2. Overdue payments incur interest at 18% p.a.\n'
          '3. Subject to jurisdiction only.\n'
          '4. Computer generated invoice under GST rules, signature not required.',
      footerNote: 'This is a computer-generated tax invoice under GST rules and requires no physical signature.',
      signatoryName: uName,
      signatoryDesignation: uRole,
      signatoryEmpId: uCode,
      signatoryEmail: uEmail,
      signatoryPhone: uPhone,
      signatorySignatureUrl: '',
      signatorySealUrl: '',
    );
  }

  factory FinanceSettingsModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> design = {};
    final rawDesign = json['invoice_design'] ?? json['invoiceDesign'];
    if (rawDesign is Map) {
      design = Map<String, dynamic>.from(rawDesign);
    } else if (rawDesign is String && rawDesign.trim().isNotEmpty) {
      try {
        final parsed = jsonDecode(rawDesign);
        if (parsed is Map) {
          design = Map<String, dynamic>.from(parsed);
        }
      } catch (_) {}
    }

    dynamic user;
    try {
      if (Get.isRegistered<StorageService>()) {
        user = StorageService.to.getUser();
      }
    } catch (_) {}

    final uName = user?.name?.toString() ?? '';
    final uEmail = user?.email?.toString() ?? '';
    final uPhone = user?.phone?.toString() ?? '';
    final uRole = user?.displayRole?.toString() ?? 'Finance Officer';
    final uCode = user?.enrollmentNo?.toString() ?? user?.code?.toString() ?? '';
    final uOrg = user?.companyName?.toString() ?? user?.organization?.name?.toString() ?? 'VMOVEXA PRIVATE LIMITED';

    return FinanceSettingsModel(
      companyName: (json['company_name'] ?? json['companyName'] ?? uOrg).toString(),
      tradeName: (json['trade_name'] ?? json['tradeName'] ?? '').toString(),
      gstin: (json['gstin'] ?? '').toString(),
      pan: (json['pan'] ?? '').toString(),
      email: (json['billing_email'] ?? json['email'] ?? uEmail).toString(),
      phone: (json['billing_phone'] ?? json['phone'] ?? uPhone).toString(),
      website: (json['website'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      bankName: (json['bank_name'] ?? json['bankName'] ?? '').toString(),
      accountName: (json['account_name'] ?? json['accountName'] ?? uOrg).toString(),
      accountNumber: (json['account_number'] ?? json['accountNumber'] ?? '').toString(),
      ifscCode: (json['ifsc_code'] ?? json['ifscCode'] ?? '').toString(),
      branch: (json['branch'] ?? '').toString(),
      upiId: (json['upi_id'] ?? json['upiId'] ?? design['upiId'] ?? design['upi_id'] ?? '').toString(),
      logoUrl: (json['logo_url'] ?? json['logoUrl'] ?? '').toString(),
      termsAndConditions: (json['terms_and_conditions'] ?? json['termsAndConditions'] ?? '1. Payment is due within 15 days of invoice issue date.\n2. Overdue payments incur interest at 18% p.a.\n3. Subject to jurisdiction only.\n4. Computer generated invoice under GST rules, signature not required.').toString(),
      footerNote: (json['footer_note'] ?? json['footerNote'] ?? design['footerNote'] ?? 'This is a computer-generated tax invoice under GST rules and requires no physical signature.').toString(),
      signatoryName: (json['signatory_name'] ?? json['signatoryName'] ?? uName).toString(),
      signatoryDesignation: (json['signatory_designation'] ?? json['signatoryDesignation'] ?? uRole).toString(),
      signatoryEmpId: (json['signatory_emp_id'] ?? json['signatoryEmpId'] ?? uCode).toString(),
      signatoryEmail: (json['signatory_email'] ?? json['signatoryEmail'] ?? uEmail).toString(),
      signatoryPhone: (json['signatory_phone'] ?? json['signatoryPhone'] ?? uPhone).toString(),
      signatorySignatureUrl: (json['signatory_signature_url'] ?? json['signatorySignatureUrl'] ?? design['signatureUrl'] ?? design['signatory_signature_url'] ?? '').toString(),
      signatorySealUrl: (json['signatory_seal_url'] ?? json['signatorySealUrl'] ?? design['sealUrl'] ?? design['signatory_seal_url'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName,
      'tradeName': tradeName,
      'gstin': gstin,
      'pan': pan,
      'email': email,
      'phone': phone,
      'website': website,
      'address': address,
      'bankName': bankName,
      'accountName': accountName,
      'accountNumber': accountNumber,
      'ifscCode': ifscCode,
      'branch': branch,
      'upiId': upiId,
      'logoUrl': logoUrl,
      'termsAndConditions': termsAndConditions,
      'footerNote': footerNote,
      'signatoryName': signatoryName,
      'signatoryDesignation': signatoryDesignation,
      'signatoryEmpId': signatoryEmpId,
      'signatoryEmail': signatoryEmail,
      'signatoryPhone': signatoryPhone,
      'signatorySignatureUrl': signatorySignatureUrl,
      'signatorySealUrl': signatorySealUrl,
    };
  }
}
