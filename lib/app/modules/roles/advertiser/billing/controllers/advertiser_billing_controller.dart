import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../data/models/advertiser_billing_model.dart';
import '../../../../../data/models/campaign_model.dart';
import '../../../../../data/services/advertiser_service.dart';
import '../../../../../routes/app_routes.dart';
import '../../utils/advertiser_palette.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';

class AdvertiserBillingController extends GetxController {
  final AdvertiserService _service = AdvertiserService.to;

  // Loading States
  final RxBool isLoading = true.obs;
  final RxBool refreshing = false.obs;
  final RxBool isDownloading = false.obs;

  // Raw API Collections
  final RxList<CampaignModel> rawCampaigns = <CampaignModel>[].obs;
  final RxList<AdvertiserInvoiceModel> rawInvoices = <AdvertiserInvoiceModel>[].obs;
  final RxList<AdvertiserTransactionModel> rawTransactions = <AdvertiserTransactionModel>[].obs;
  final RxDouble walletBalance = 0.0.obs;

  // Invoices & Tax Receipts: Filter Tabs & Search & Pagination
  // Tabs: 'all' | 'pending' | 'paid'
  final RxString selectedInvoiceTab = 'all'.obs;
  final RxString invoiceSearch = ''.obs;
  final RxInt invoicePage = 1.obs;
  final int invoicePageSize = 10;

  // Transactions Ledger: View Mode, Search & Pagination
  final RxString txViewMode = 'card'.obs; // 'card' | 'table'
  final RxString txSearch = ''.obs;
  final RxInt txPage = 1.obs;
  final int txPageSize = 10;

  @override
  void onInit() {
    super.onInit();
    loadAllBillingData();
  }

  /// Initial & Refresh Data Loader
  Future<void> loadAllBillingData() async {
    isLoading.value = true;
    try {
      await _fetchData();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> handleRefresh() async {
    refreshing.value = true;
    try {
      await _fetchData();
    } finally {
      refreshing.value = false;
    }
  }

  Future<void> _fetchData() async {
    try {
      try {
        final campRes = await _service.getCampaigns(ownerType: 'advertiser', page: 1, limit: 100);
        if (campRes.success && campRes.data != null) {
          rawCampaigns.assignAll(campRes.data!);
        }
      } catch (e) {
        debugPrint('[Billing] Campaign fetch error: $e');
      }

      try {
        final invRes = await _service.getBillingInvoices();
        if (invRes.success && invRes.data != null) {
          rawInvoices.assignAll(invRes.data!);
        }
      } catch (e) {
        debugPrint('[Billing] Invoices fetch error: $e');
      }

      try {
        final txRes = await _service.getBillingTransactions();
        if (txRes.success && txRes.data != null) {
          rawTransactions.assignAll(txRes.data!);
        }
      } catch (e) {
        debugPrint('[Billing] Transactions fetch error: $e');
      }

      try {
        final walletRes = await _service.getBillingWallet();
        if (walletRes.success && walletRes.data is Map) {
          final wData = walletRes.data as Map;
          final bal = wData['balance'] ?? wData['wallet_balance'] ?? 0.0;
          walletBalance.value = bal is num ? bal.toDouble() : (double.tryParse(bal.toString()) ?? 0.0);
        }
      } catch (e) {
        debugPrint('[Billing] Wallet fetch error: $e');
      }
    } catch (e) {
      debugPrint('[AdvertiserBillingController] Error fetching billing data: $e');
    }
  }

  // ==========================================================
  // CAMPAIGNS & BILLING NORMALIZATION (Matches BillingPaymentsPage.jsx)
  // ==========================================================

  /// Approved Campaigns Only (approved, live, completed, or paid)
  List<CampaignModel> get approvedCampaigns {
    return rawCampaigns.where((c) {
      final status = c.status.toLowerCase();
      final isPaid = c.isPaid;
      return status == 'approved' || status == 'live' || status == 'completed' || isPaid;
    }).toList();
  }

  List<CampaignModel> get pendingCampaigns {
    return approvedCampaigns.where((c) => !c.isPaid).toList();
  }

  List<CampaignModel> get paidCampaigns {
    return approvedCampaigns.where((c) => c.isPaid).toList();
  }

  /// Master Invoices List: Consolidates both DB Invoices and Approved Campaigns seamlessly
  List<BillingInvoiceItem> get allInvoices {
    final list = <BillingInvoiceItem>[];
    final seenCampaignCodes = <String>{};

    // 1. Process DB Invoices
    for (final inv in rawInvoices) {
      final invPo = (inv.poReference ?? '').trim();

      // Find matching campaign
      CampaignModel? matchedCamp;
      for (final c in rawCampaigns) {
        final campCode = (c.code ?? '').trim();
        final campId = c.id.toString();
        if (invPo.isNotEmpty &&
            (campCode.toLowerCase() == invPo.toLowerCase() ||
                campId == invPo ||
                'CMP-$campId'.toLowerCase() == invPo.toLowerCase() ||
                invPo.toLowerCase() == 'CMP-$campCode'.toLowerCase())) {
          matchedCamp = c;
          break;
        }
      }

      final resolvedCode = matchedCamp?.code ??
          (invPo.startsWith('CMP-') ? invPo : null) ??
          (matchedCamp != null ? 'CMP-${matchedCamp.id}' : null);

      // Only include invoices related to campaigns of advertiser portal (matches BillingPaymentsPage.jsx)
      final isCampaignRelated = matchedCamp != null ||
          (invPo.isNotEmpty && invPo.startsWith('CMP-')) ||
          (inv.type == 'ad_spend' && resolvedCode != null) ||
          (inv.payerType == 'advertiser');

      if (!isCampaignRelated) {
        continue;
      }
      if (matchedCamp == null && inv.payerType == 'government') {
        continue;
      }

      if (resolvedCode != null) {
        seenCampaignCodes.add(resolvedCode.toLowerCase());
      }
      if (matchedCamp != null) {
        seenCampaignCodes.add(matchedCamp.id.toString().toLowerCase());
        seenCampaignCodes.add('cmp-${matchedCamp.id}'.toLowerCase());
        if (matchedCamp.code != null && matchedCamp.code!.trim().isNotEmpty) {
          seenCampaignCodes.add(matchedCamp.code!.trim().toLowerCase());
        }
      }
      if (invPo.isNotEmpty) {
        seenCampaignCodes.add(invPo.toLowerCase());
      }

      final isPaid = inv.isPaid || (matchedCamp != null && matchedCamp.isPaid);

      double base = 0.0;
      double gst = 0.0;
      double total = 0.0;

      if (matchedCamp != null) {
        final calc = _calculateCampaignAmounts(matchedCamp);
        base = calc['base']!;
        gst = calc['gst']!;
        total = calc['total']!;
      } else {
        total = inv.total ?? 0.0;
        base = inv.subtotal ?? (total / 1.18);
        gst = inv.tax ?? (total - base);
      }

      list.add(BillingInvoiceItem(
        id: inv.code ?? 'INV-${inv.id ?? list.length + 1}',
        numericId: inv.id,
        date: _formatDate(inv.issuedAt),
        dueDate: inv.dueAt != null ? _formatDate(inv.dueAt) : null,
        campaign: matchedCamp?.title ?? inv.customerName ?? resolvedCode ?? 'campaign_ad_fallback'.tr,
        campaignCode: resolvedCode ?? '—',
        clientBrand: matchedCamp?.brandName ?? matchedCamp?.clientCompany ?? inv.customerName ?? '—',
        poReference: inv.poReference,
        campCode: resolvedCode,
        amount: total,
        baseAmount: base,
        gstAmount: gst,
        status: isPaid ? 'paid_status_label'.tr : 'pending'.tr,
        isPaid: isPaid,
        paymentToken: matchedCamp?.paymentBreakdown?['paymentToken']?.toString(),
        fileUrl: inv.fileUrl,
        matchedCamp: matchedCamp,
      ));
    }

    // 2. Approved & Live campaigns that aren't yet recorded as separate Invoice entities
    for (final camp in approvedCampaigns) {
      final campCodeKey = (camp.code ?? '').toLowerCase();
      final campIdKey = camp.id.toString().toLowerCase();

      if (!seenCampaignCodes.contains(campCodeKey) &&
          !seenCampaignCodes.contains(campIdKey) &&
          !seenCampaignCodes.contains('cmp-$campIdKey')) {
        final resolvedCode = camp.code ?? 'CMP-${camp.id}';
        final isPaid = camp.isPaid;
        final calc = _calculateCampaignAmounts(camp);

        list.add(BillingInvoiceItem(
          id: 'INV-${camp.id}',
          numericId: camp.id,
          date: _formatDate(camp.createdAt),
          dueDate: camp.startDate,
          campaign: camp.title ?? 'untitled_campaign'.tr,
          campaignCode: resolvedCode,
          clientBrand: camp.brandName ?? camp.clientCompany ?? '—',
          poReference: camp.code,
          campCode: resolvedCode,
          amount: calc['total']!,
          baseAmount: calc['base']!,
          gstAmount: calc['gst']!,
          status: isPaid ? 'paid_status_label'.tr : 'pending'.tr,
          isPaid: isPaid,
          paymentToken: camp.paymentBreakdown?['paymentToken']?.toString(),
          matchedCamp: camp,
        ));
      }
    }

    return list;
  }

  Map<String, double> _calculateCampaignAmounts(CampaignModel c) {
    Map<String, dynamic> breakdown = {};
    if (c.paymentBreakdown != null) {
      if (c.paymentBreakdown is Map) {
        breakdown = Map<String, dynamic>.from(c.paymentBreakdown as Map);
      } else if (c.paymentBreakdown is String) {
        try {
          breakdown = jsonDecode(c.paymentBreakdown as String);
        } catch (_) {}
      }
    }

    double parseVal(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    final baseBudget = breakdown['baseAmount'] != null ? parseVal(breakdown['baseAmount']) : (c.rawBudget ?? 0.0);
    final gstAmount = breakdown['gstAmount'] != null
        ? parseVal(breakdown['gstAmount'])
        : (breakdown['items'] != null ? 0.0 : (baseBudget * 0.18).roundToDouble());
    final totalAmount = breakdown['totalAmount'] != null ? parseVal(breakdown['totalAmount']) : (baseBudget + gstAmount);

    return {
      'base': baseBudget,
      'gst': gstAmount,
      'total': totalAmount,
    };
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    try {
      final dt = DateTime.parse(raw);
      return '${dt.day.toString().padLeft(2, '0')} ${_monthName(dt.month)} ${dt.year}';
    } catch (_) {
      return raw.split('T').first;
    }
  }

  String _monthName(int month) {
    return AdvertiserL10n.shortMonth(month);
  }

  // ==========================================================
  // TOP 3 KPI VALUES (100% Matches BillingPaymentsPage.jsx)
  // ==========================================================

  int get allInvoicesCount => allInvoices.length;
  int get invoicePaidCount => allInvoices.where((i) => i.isPaid).length;
  int get invoicePendingCount => allInvoices.where((i) => !i.isPaid).length;

  /// Payment Pending KPI Total: Matches Admin Panel pendingCampaigns.reduce(...)
  double get pendingTotal {
    return pendingCampaigns.fold(0.0, (sum, c) => sum + _calculateCampaignAmounts(c)['total']!);
  }

  /// Paid & Live on Screens KPI Total: Matches Admin Panel paidCampaigns.reduce(...)
  double get paidTotal {
    return paidCampaigns.fold(0.0, (sum, c) => sum + _calculateCampaignAmounts(c)['total']!);
  }

  String formatCurrency(double val) {
    return '₹${val.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d+?)(?=(\d\d)+(\d)(?!\d))'),
          (m) => '${m[1]},',
        )}';
  }

  // ==========================================================
  // INVOICES FILTERING & PAGINATION
  // ==========================================================

  List<BillingInvoiceItem> get filteredInvoices {
    final query = invoiceSearch.value.trim().toLowerCase();
    final tab = selectedInvoiceTab.value;

    return allInvoices.where((inv) {
      // 1. Tab status filter ('pending' / 'awaiting' / 'paid')
      if ((tab == 'pending' || tab == 'awaiting') && inv.isPaid) return false;
      if (tab == 'paid' && !inv.isPaid) return false;

      // 2. Search query filter
      if (query.isNotEmpty) {
        final matchId = inv.id.toLowerCase().contains(query);
        final matchCamp = inv.campaign.toLowerCase().contains(query);
        final matchCode = inv.campaignCode.toLowerCase().contains(query);
        final matchBrand = inv.clientBrand.toLowerCase().contains(query);
        if (!matchId && !matchCamp && !matchCode && !matchBrand) return false;
      }

      return true;
    }).toList();
  }

  int get totalInvoicePages => (filteredInvoices.length / invoicePageSize).ceil().clamp(1, 9999);

  List<BillingInvoiceItem> get paginatedInvoices {
    final from = (invoicePage.value - 1) * invoicePageSize;
    if (from >= filteredInvoices.length) return [];
    return filteredInvoices.skip(from).take(invoicePageSize).toList();
  }

  void setInvoiceTab(String tab) {
    selectedInvoiceTab.value = tab;
    invoicePage.value = 1;
  }

  void nextInvoicePage() {
    if (invoicePage.value < totalInvoicePages) {
      invoicePage.value++;
    }
  }

  void prevInvoicePage() {
    if (invoicePage.value > 1) {
      invoicePage.value--;
    }
  }

  // ==========================================================
  // TRANSACTIONS FILTERING & PAGINATION
  // ==========================================================

  List<AdvertiserTransactionModel> get filteredTransactions {
    final query = txSearch.value.trim().toLowerCase();
    return rawTransactions.where((tx) {
      if (query.isEmpty) return true;
      final matchId = (tx.code ?? '').toLowerCase().contains(query);
      final matchDesc = (tx.description ?? '').toLowerCase().contains(query);
      final matchRef = (tx.gatewayRef ?? tx.invoiceCode ?? '').toLowerCase().contains(query);
      return matchId || matchDesc || matchRef;
    }).toList();
  }

  int get totalTxPages => (filteredTransactions.length / txPageSize).ceil().clamp(1, 9999);

  List<AdvertiserTransactionModel> get paginatedTransactions {
    final from = (txPage.value - 1) * txPageSize;
    if (from >= filteredTransactions.length) return [];
    return filteredTransactions.skip(from).take(txPageSize).toList();
  }

  void nextTxPage() {
    if (txPage.value < totalTxPages) {
      txPage.value++;
    }
  }

  void prevTxPage() {
    if (txPage.value > 1) {
      txPage.value--;
    }
  }

  // ==========================================================
  // ACTIONS: View Details, Tax Invoice Sheet, Download PDF
  // ==========================================================

  void openCampaignDetails(BillingInvoiceItem inv) {
    if (inv.matchedCamp != null) {
      Get.toNamed(Routes.CAMPAIGN_DETAILS, arguments: inv.matchedCamp);
    } else {
      Get.toNamed(Routes.CAMPAIGN_DETAILS, arguments: {'code': inv.campaignCode, 'id': inv.numericId});
    }
  }

  /// Download and save Tax Invoice document from real backend invoice endpoints (matches BillingPaymentsPage.jsx)
  Future<void> downloadInvoicePdf(BillingInvoiceItem inv) async {
    isDownloading.value = true;
    try {
      Uint8List? bytes;
      String? serverFilename;
      String? lastError;

      // 1. Direct fileUrl if backend provided one
      if (inv.fileUrl != null && inv.fileUrl!.trim().isNotEmpty) {
        final directRes = await _service.downloadReportFile(inv.fileUrl!.trim());
        if (directRes.success && directRes.bytes != null && directRes.bytes!.isNotEmpty) {
          bytes = directRes.bytes;
          serverFilename = directRes.filename;
        } else {
          lastError = directRes.errorMessage;
        }
      }

      // 2. Backend /billing/invoices/:id/html endpoint (matches billingService.openInvoice)
      final invKey = (inv.numericId?.toString().trim().isNotEmpty == true)
          ? inv.numericId.toString().trim()
          : (inv.poReference?.trim().isNotEmpty == true
              ? inv.poReference!.trim()
              : (inv.campCode?.trim().isNotEmpty == true ? inv.campCode!.trim() : inv.id));

      if (bytes == null && invKey.isNotEmpty && !invKey.startsWith('INV-')) {
        final htmlRes = await _service.downloadInvoiceHtml(invKey);
        if (htmlRes.success && htmlRes.bytes != null && htmlRes.bytes!.isNotEmpty) {
          bytes = htmlRes.bytes;
          serverFilename = htmlRes.filename;
        } else {
          lastError = htmlRes.errorMessage ?? lastError;
        }
      }

      // 3. Campaign public-invoice fallback (matches handleOpenCampaignInvoice in BillingPaymentsPage.jsx)
      final campId = inv.matchedCamp?.id.toString() ??
          (inv.numericId != null ? inv.numericId.toString() : null);
      if (bytes == null && campId != null && campId.isNotEmpty) {
        final campRes = await _service.downloadCampaignPublicInvoice(
          campId,
          token: inv.paymentToken,
        );
        if (campRes.success && campRes.bytes != null && campRes.bytes!.isNotEmpty) {
          bytes = campRes.bytes;
          serverFilename = campRes.filename;
        } else {
          lastError = campRes.errorMessage ?? lastError;
        }
      }

      if (bytes == null || bytes.isEmpty) {
        throw Exception(lastError ?? 'download_failed_title'.tr);
      }

      final safeId = inv.id.replaceAll(RegExp(r'[^\w\-]'), '_');
      final isPdfBytes = bytes.length >= 4 &&
          bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46; // %PDF
      final defaultExt = isPdfBytes ? 'pdf' : 'html';
      final fileName = (serverFilename != null && serverFilename.trim().isNotEmpty)
          ? serverFilename.trim().replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
          : 'INVOICE_$safeId.$defaultExt';

      Directory saveDir;
      if (Platform.isAndroid) {
        final downloadDir = Directory('/storage/emulated/0/Download');
        if (await downloadDir.exists()) {
          saveDir = downloadDir;
        } else {
          saveDir = Directory.systemTemp;
        }
      } else {
        saveDir = Directory.systemTemp;
      }

      final file = File('${saveDir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);

      Get.snackbar(
        'invoice_downloaded_title'.tr,
        'saved_to_prefix'.trParams({'path': file.path}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        mainButton: TextButton(
          onPressed: () => _openDownloadedFile(file.path),
          child: Text('open'.tr.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      );

      _showDownloadSuccessSheet(inv, file.path);
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'download_failed_title'.tr,
        'could_not_save_invoice_err'.trParams({'error': msg}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isDownloading.value = false;
    }
  }

  void _showDownloadSuccessSheet(BillingInvoiceItem inv, String filePath) {
    final p = AdvertiserPalette.current;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: p.cardBorder, width: 1.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: p.greenPillBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('tax_invoice_saved'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        inv.id,
                        style: TextStyle(color: p.violetText, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Row(
                children: [
                  Icon(Icons.folder_open_rounded, color: p.iconSecondary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      filePath,
                      style: TextStyle(color: p.textBody, fontSize: 11, fontFamily: 'monospace'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, color: Color(0xFF8B5CF6), size: 18),
                    tooltip: 'copy_path'.tr,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: filePath));
                      Get.snackbar('copied_title'.tr, 'path_copied_clipboard_msg'.tr,
                          snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 2));
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.textBody,
                      side: BorderSide(color: p.cardBorder),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text('close'.tr, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.back();
                      _openDownloadedFile(filePath);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.visibility_rounded, size: 16),
                    label: Text('open_file'.tr, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> _openDownloadedFile(String filePath) async {
    try {
      final uri = Uri.file(filePath);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        Get.snackbar(
          'file_saved'.tr,
          'file_saved_downloads_dir'.trParams({'path': filePath}),
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (_) {
      Get.snackbar(
        'file_saved'.tr,
        'file_saved_downloads_dir'.trParams({'path': filePath}),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

