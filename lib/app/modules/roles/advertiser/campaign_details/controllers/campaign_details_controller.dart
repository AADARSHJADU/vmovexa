// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:vmovexa/app/data/models/campaign_model.dart';
// import 'package:vmovexa/app/data/services/advertiser_service.dart';
// import '../../../../../routes/app_routes.dart';
//
// class CampaignDetailsController extends GetxController {
//   late Rx<CampaignModel> campaign;
//
//   // Active section tab: 'overview', 'media_fleet', 'schedule_budget', 'payment_qr'
//   final RxString activeSectionTab = 'overview'.obs;
//
//   final RxInt qrScans = 1420.obs;
//   final RxInt vmovexaLeads = 320.obs;
//   final RxDouble qrConversion = 22.5.obs;
//
//   final RxBool isLoading = false.obs;
//   final RxBool isActionLoading = false.obs;
//   final RxList<CampaignReviewModel> reviews = <CampaignReviewModel>[].obs;
//
//   // Share Payment Dialog Form Controllers
//   final smsPhoneController = TextEditingController();
//   final emailInvoiceController = TextEditingController();
//   final RxBool isSharingPayment = false.obs;
//
//   AdvertiserService get _service => AdvertiserService.to;
//
//   @override
//   void onInit() {
//     super.onInit();
//     final dynamic arg = Get.arguments;
//     if (arg is CampaignModel) {
//       campaign = arg.obs;
//     } else if (arg is Map && arg['campaign'] is CampaignModel) {
//       campaign = (arg['campaign'] as CampaignModel).obs;
//     } else {
//       campaign = CampaignModel(
//         id: 'CMP-2026-000124',
//         title: 'Summer Sale 2026',
//         brandName: 'City Mart',
//         startDate: '2026-05-20',
//         endDate: '2026-06-10',
//         budget: 250000.0,
//         status: 'pending_approval',
//       ).obs;
//     }
//
//     _syncFormDefaults();
//
//     // Bind stats if available on campaign model
//     if (campaign.value.stats != null) {
//       qrScans.value = campaign.value.stats!.qrScans;
//       vmovexaLeads.value = campaign.value.stats!.leads;
//       qrConversion.value = campaign.value.stats!.conversionRate;
//     }
//
//     refreshCampaignDetails();
//   }
//
//   void _syncFormDefaults() {
//     smsPhoneController.text = campaign.value.clientPhone ?? '';
//     emailInvoiceController.text = campaign.value.clientEmail ?? '';
//   }
//
//   void setSectionTab(String tab) {
//     activeSectionTab.value = tab;
//   }
//
//   /// GET /api/v1/campaigns/:id
//   Future<void> refreshCampaignDetails() async {
//     if (campaign.value.id.isEmpty) return;
//     isLoading.value = true;
//     try {
//       final res = await _service.getCampaignById(campaign.value.id);
//       if (res.success && res.data != null) {
//         campaign.value = res.data!;
//         _syncFormDefaults();
//         if (campaign.value.stats != null) {
//           qrScans.value = campaign.value.stats!.qrScans;
//           vmovexaLeads.value = campaign.value.stats!.leads;
//           qrConversion.value = campaign.value.stats!.conversionRate;
//         }
//       }
//
//       // Fetch reviews
//       final reviewsRes = await _service.getCampaignReviews(campaign.value.id);
//       if (reviewsRes.success && reviewsRes.data != null) {
//         reviews.assignAll(reviewsRes.data!);
//       }
//     } catch (e) {
//       debugPrint('Error refreshing campaign details: $e');
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   /// POST /api/v1/campaigns/:id/start
//   Future<void> startCampaign() async {
//     if (isActionLoading.value) return;
//     isActionLoading.value = true;
//     try {
//       final res = await _service.startCampaign(campaign.value.id);
//       if (res.success) {
//         Get.snackbar('success'.tr, 'campaign_started_live_msg'.tr,
//             backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
//         await refreshCampaignDetails();
//       } else {
//         Get.snackbar('Error', res.message ?? 'Failed to start campaign',
//             backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//       }
//     } catch (e) {
//       debugPrint('Error starting campaign: $e');
//     } finally {
//       isActionLoading.value = false;
//     }
//   }
//
//   /// POST /api/v1/campaigns/:id/pause
//   Future<void> pauseCampaign() async {
//     if (isActionLoading.value) return;
//     isActionLoading.value = true;
//     try {
//       final res = await _service.pauseCampaign(campaign.value.id);
//       if (res.success) {
//         Get.snackbar('success'.tr, 'campaign_paused_msg'.tr,
//             backgroundColor: const Color(0xFFF97316), colorText: Colors.white);
//         await refreshCampaignDetails();
//       } else {
//         Get.snackbar('Error', res.message ?? 'Failed to pause campaign',
//             backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//       }
//     } catch (e) {
//       debugPrint('Error pausing campaign: $e');
//     } finally {
//       isActionLoading.value = false;
//     }
//   }
//
//   /// POST /api/v1/campaigns/:id/end
//   Future<void> endCampaign() async {
//     if (isActionLoading.value) return;
//     isActionLoading.value = true;
//     try {
//       final res = await _service.endCampaign(campaign.value.id);
//       if (res.success) {
//         Get.snackbar('success'.tr, 'campaign_completed_stopped_msg'.tr,
//             backgroundColor: const Color(0xFF3B82F6), colorText: Colors.white);
//         await refreshCampaignDetails();
//       } else {
//         Get.snackbar('Error', res.message ?? 'Failed to complete campaign',
//             backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//       }
//     } catch (e) {
//       debugPrint('Error ending campaign: $e');
//     } finally {
//       isActionLoading.value = false;
//     }
//   }
//
//   Future<void> confirmEndCampaign() async {
//     final confirmed = await Get.dialog<bool>(
//       AlertDialog(
//         backgroundColor: const Color(0xFF1E293B),
//         title: const Text('End Campaign Broadcast',
//             style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//         content: Text(
//             'Are you sure you want to end "${campaign.value.displayTitle}"? Ad broadcast on screens will be permanently terminated.',
//             style: const TextStyle(color: Color(0xFF94A3B8))),
//         actions: [
//           TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
//           TextButton(
//             onPressed: () => Get.back(result: true),
//             child: const Text('End Broadcast',
//                 style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
//           ),
//         ],
//       ),
//     );
//
//     if (confirmed == true) {
//       await endCampaign();
//     }
//   }
//
//   /// DELETE /api/v1/campaigns/:id
//   Future<void> confirmDeleteCampaign() async {
//     final confirmed = await Get.dialog<bool>(
//       AlertDialog(
//         backgroundColor: const Color(0xFF1E293B),
//         title: const Text('Delete Campaign',
//             style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//         content: Text(
//             'Are you sure you want to delete "${campaign.value.displayTitle}"? This action cannot be undone.',
//             style: const TextStyle(color: Color(0xFF94A3B8))),
//         actions: [
//           TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
//           TextButton(
//             onPressed: () => Get.back(result: true),
//             child: const Text('Delete',
//                 style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
//           ),
//         ],
//       ),
//     );
//
//     if (confirmed == true) {
//       final res = await _service.deleteCampaign(campaign.value.id);
//       if (res.success) {
//         Get.back();
//         Get.snackbar('success'.tr, 'campaign_deleted_msg'.tr,
//             backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
//       } else {
//         Get.snackbar('Error', res.message ?? 'Failed to delete',
//             backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//       }
//     }
//   }
//
//   /// Navigation to Edit
//   void goToEdit() {
//     Get.toNamed(Routes.CREATE_CAMPAIGN, arguments: {'campaign': campaign.value, 'isEdit': true})
//         ?.then((_) => refreshCampaignDetails());
//   }
//
//   /// Navigation to Analytics
//   void goToAnalytics() {
//     Get.toNamed(Routes.CAMPAIGN_ANALYTICS, arguments: campaign.value)
//         ?.then((_) => refreshCampaignDetails());
//   }
//
//   /// POST /api/v1/campaigns/:id/share-payment-link
//   Future<void> sharePaymentLink({required String channel, required String recipient}) async {
//     if (recipient.trim().isEmpty) {
//       Get.snackbar('required_label'.tr, 'Please enter recipient $channel address',
//           backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//       return;
//     }
//
//     isSharingPayment.value = true;
//     try {
//       final payload = {
//         'channel': channel,
//         if (channel == 'sms') 'recipientPhone': recipient.trim(),
//         if (channel == 'email') 'recipientEmail': recipient.trim(),
//       };
//       final res = await _service.sharePaymentLink(campaign.value.id, payload);
//       if (res.success) {
//         Get.back(); // close modal if open
//         Get.snackbar('Link Sent', res.message ?? 'Payment checkout link queued successfully',
//             backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
//       } else {
//         Get.snackbar('Error', res.message ?? 'Failed to send payment link',
//             backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//       }
//     } catch (e) {
//       Get.snackbar('Error', 'Unexpected error: $e',
//           backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//     } finally {
//       isSharingPayment.value = false;
//     }
//   }
//
//   /// Shows the share checkout link modal
//   void showSharePaymentModal() {
//     Get.bottomSheet(
//       Container(
//         padding: const EdgeInsets.all(20),
//         decoration: const BoxDecoration(
//           color: Color(0xFF1E293B),
//           borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//         ),
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text('Share Checkout Link',
//                       style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
//                   IconButton(
//                     icon: const Icon(Icons.close, color: Colors.white70, size: 20),
//                     onPressed: () => Get.back(),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//
//               // SMS Option
//               const Text('Send SMS Checkout Link',
//                   style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               Row(
//                 children: [
//                   Expanded(
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 12),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF0F172A),
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: const Color(0xFF334155)),
//                       ),
//                       child: TextField(
//                         controller: smsPhoneController,
//                         keyboardType: TextInputType.phone,
//                         style: const TextStyle(color: Colors.white, fontSize: 13),
//                         decoration: const InputDecoration(
//                           hintText: 'Enter client mobile...',
//                           hintStyle: TextStyle(color: Color(0xFF64748B), fontSize: 12),
//                           border: InputBorder.none,
//                           prefixIcon: Icon(Icons.phone_iphone_rounded, size: 16, color: Color(0xFF60A5FA)),
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   ElevatedButton(
//                     onPressed: () => sharePaymentLink(channel: 'sms', recipient: smsPhoneController.text),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF2563EB),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//                     ),
//                     child: const Text('Send SMS', style: TextStyle(color: Colors.white, fontSize: 11)),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 18),
//
//               // Email Option
//               const Text('Send Email Invoice & Checkout',
//                   style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
//               const SizedBox(height: 6),
//               Row(
//                 children: [
//                   Expanded(
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 12),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF0F172A),
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: const Color(0xFF334155)),
//                       ),
//                       child: TextField(
//                         controller: emailInvoiceController,
//                         keyboardType: TextInputType.emailAddress,
//                         style: const TextStyle(color: Colors.white, fontSize: 13),
//                         decoration: const InputDecoration(
//                           hintText: 'Enter client email...',
//                           hintStyle: TextStyle(color: Color(0xFF64748B), fontSize: 12),
//                           border: InputBorder.none,
//                           prefixIcon: Icon(Icons.mail_outline_rounded, size: 16, color: Color(0xFF8B5CF6)),
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   ElevatedButton(
//                     onPressed: () => sharePaymentLink(channel: 'email', recipient: emailInvoiceController.text),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF7C3AED),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//                     ),
//                     child: const Text('Send Email', style: TextStyle(color: Colors.white, fontSize: 11)),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//             ],
//           ),
//         ),
//       ),
//       isScrollControlled: true,
//     );
//   }
//
//   final RxBool isRecordingOfflinePayment = false.obs;
//
//   Future<bool> recordOfflinePayment({
//     required double amount,
//     required String referenceNumber,
//     required String bankName,
//     String offlineMethod = 'bank_transfer',
//     String? remarks,
//   }) async {
//     isRecordingOfflinePayment.value = true;
//     try {
//       final payload = {
//         'amount': amount,
//         'offlineMethod': offlineMethod,
//         'referenceNumber': referenceNumber.trim(),
//         'utrNumber': referenceNumber.trim(),
//         'bankName': bankName.trim(),
//         'currency': 'INR',
//         if (remarks != null && remarks.trim().isNotEmpty) 'remarks': remarks.trim(),
//       };
//
//       final res = await _service.recordOfflinePayment(campaign.value.id, payload);
//       if (res.success) {
//         Get.back(); // close modal
//         Get.snackbar(
//           'Payment Recorded',
//           'Offline payment clearance submitted. Awaiting finance confirmation.',
//           backgroundColor: const Color(0xFF10B981),
//           colorText: Colors.white,
//           snackPosition: SnackPosition.BOTTOM,
//         );
//         await refreshCampaignDetails();
//         return true;
//       } else {
//         Get.snackbar(
//           'Error',
//           res.message ?? 'Could not record offline payment.',
//           backgroundColor: const Color(0xFFEF4444),
//           colorText: Colors.white,
//           snackPosition: SnackPosition.BOTTOM,
//         );
//         return false;
//       }
//     } catch (e) {
//       Get.snackbar(
//         'Error',
//         'Failed to record offline payment: $e',
//         backgroundColor: const Color(0xFFEF4444),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.BOTTOM,
//       );
//       return false;
//     } finally {
//       isRecordingOfflinePayment.value = false;
//     }
//   }
//
//   void showOfflinePaymentModal() {
//     const methods = [
//       {'id': 'bank_transfer', 'label': 'Bank Transfer'},
//       {'id': 'neft', 'label': 'NEFT'},
//       {'id': 'rtgs', 'label': 'RTGS'},
//       {'id': 'imps', 'label': 'IMPS'},
//       {'id': 'upi_manual', 'label': 'UPI / QR'},
//       {'id': 'cheque', 'label': 'Cheque'},
//     ];
//
//     String selectedMethod = 'bank_transfer';
//     final utrController = TextEditingController();
//     final bankController = TextEditingController();
//     final remarksController = TextEditingController();
//     final double defaultAmount = campaign.value.rawBudget ?? 0.0;
//
//     Get.bottomSheet(
//       StatefulBuilder(builder: (context, setState) {
//         return Container(
//           padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
//           decoration: const BoxDecoration(
//             color: Color(0xFF1E293B),
//             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       'Record Offline Payment',
//                       style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.close, color: Colors.white70, size: 20),
//                       onPressed: () => Get.back(),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//
//                 // Amount info
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF0F172A),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: const Color(0xFF334155)),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       const Text('Total Budget Amount:', style: TextStyle(color: Colors.white70, fontSize: 12)),
//                       Text(
//                         '₹${defaultAmount.toStringAsFixed(2)}',
//                         style: const TextStyle(color: Color(0xFF10B981), fontSize: 14, fontWeight: FontWeight.bold),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 14),
//
//                 // Clearance method selector
//                 const Text('Clearance Method', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 6),
//                 Wrap(
//                   spacing: 6,
//                   runSpacing: 6,
//                   children: methods.map((m) {
//                     final isSel = selectedMethod == m['id'];
//                     return ChoiceChip(
//                       label: Text(m['label']!),
//                       selected: isSel,
//                       selectedColor: const Color(0xFF2563EB),
//                       backgroundColor: const Color(0xFF0F172A),
//                       labelStyle: TextStyle(
//                         color: isSel ? Colors.white : Colors.white60,
//                         fontSize: 11,
//                         fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
//                       ),
//                       onSelected: (val) {
//                         if (val) setState(() => selectedMethod = m['id']!);
//                       },
//                     );
//                   }).toList(),
//                 ),
//                 const SizedBox(height: 14),
//
//                 // UTR / Reference number
//                 const Text('UTR / Transaction Reference No. *', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 6),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF0F172A),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: const Color(0xFF334155)),
//                   ),
//                   child: TextField(
//                     controller: utrController,
//                     style: const TextStyle(color: Colors.white, fontSize: 13),
//                     decoration: const InputDecoration(
//                       hintText: 'e.g. UTR1234567890 / Bank Ref ID',
//                       hintStyle: TextStyle(color: Color(0xFF64748B), fontSize: 12),
//                       border: InputBorder.none,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//
//                 // Bank Name
//                 const Text('Remitting Bank Name *', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 6),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF0F172A),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: const Color(0xFF334155)),
//                   ),
//                   child: TextField(
//                     controller: bankController,
//                     style: const TextStyle(color: Colors.white, fontSize: 13),
//                     decoration: const InputDecoration(
//                       hintText: 'e.g. State Bank of India, HDFC, ICICI',
//                       hintStyle: TextStyle(color: Color(0xFF64748B), fontSize: 12),
//                       border: InputBorder.none,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//
//                 // Remarks
//                 const Text('Remarks (Optional)', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 6),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF0F172A),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: const Color(0xFF334155)),
//                   ),
//                   child: TextField(
//                     controller: remarksController,
//                     style: const TextStyle(color: Colors.white, fontSize: 13),
//                     decoration: const InputDecoration(
//                       hintText: 'Notes for finance approval team...',
//                       hintStyle: TextStyle(color: Color(0xFF64748B), fontSize: 12),
//                       border: InputBorder.none,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 18),
//
//                 // Submit button
//                 Obx(() {
//                   final loading = isRecordingOfflinePayment.value;
//                   return SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: loading
//                           ? null
//                           : () {
//                               if (utrController.text.trim().isEmpty) {
//                                 Get.snackbar('required_label'.tr, 'Please enter UTR / Reference number', backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//                                 return;
//                               }
//                               if (bankController.text.trim().isEmpty) {
//                                 Get.snackbar('required_label'.tr, 'Please enter remitting bank name', backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//                                 return;
//                               }
//                               recordOfflinePayment(
//                                 amount: defaultAmount,
//                                 referenceNumber: utrController.text.trim(),
//                                 bankName: bankController.text.trim(),
//                                 offlineMethod: selectedMethod,
//                                 remarks: remarksController.text.trim(),
//                               );
//                             },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF10B981),
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                       ),
//                       child: loading
//                           ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
//                           : const Text('Submit Offline Payment', style: TextStyle(fontWeight: FontWeight.bold)),
//                     ),
//                   );
//                 }),
//               ],
//             ),
//           ),
//         );
//       }),
//       isScrollControlled: true,
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/services/advertiser_service.dart';
import '../../../../../routes/app_routes.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';

class NormalizedCampaignMedia {
  final String id;
  final String type; // 'Image' | 'Video' | 'PDF' | 'URL'
  final String url;
  final String rawUrl;
  final String name;
  final String size;
  final String resolution;
  final String duration;
  final String? youtubeId;
  final String thumbUrl;

  const NormalizedCampaignMedia({
    required this.id,
    required this.type,
    required this.url,
    required this.rawUrl,
    required this.name,
    required this.size,
    required this.resolution,
    required this.duration,
    this.youtubeId,
    required this.thumbUrl,
  });
}

class CampaignDetailsController extends GetxController {
  late Rx<CampaignModel> campaign;
  final RxBool isNotFound = false.obs;

  // Active section tab: 'all', 'overview', 'media_fleet', 'schedule_budget', 'payment_qr'
  final RxString activeSectionTab = 'all'.obs;
  final RxnString expandedAdId = RxnString();
  final RxSet<String> expandedPlaylistAdIds = <String>{}.obs;
  final RxSet<String> expandedGeoAdIds = <String>{}.obs;
  final RxSet<String> expandedScheduleAdIds = <String>{}.obs;
  final RxBool showCompactAdDetails = false.obs;

  void toggleAdExpanded(String adId) {
    if (expandedAdId.value == adId) {
      expandedAdId.value = null;
    } else {
      expandedAdId.value = adId;
      expandedPlaylistAdIds.add(adId);
      expandedGeoAdIds.add(adId);
      expandedScheduleAdIds.add(adId);
    }
  }

  void toggleAdPlaylist(String adId) {
    if (expandedPlaylistAdIds.contains(adId)) {
      expandedPlaylistAdIds.remove(adId);
    } else {
      expandedPlaylistAdIds.add(adId);
    }
  }

  void toggleAdGeo(String adId) {
    if (expandedGeoAdIds.contains(adId)) {
      expandedGeoAdIds.remove(adId);
    } else {
      expandedGeoAdIds.add(adId);
    }
  }

  void toggleAdSchedule(String adId) {
    if (expandedScheduleAdIds.contains(adId)) {
      expandedScheduleAdIds.remove(adId);
    } else {
      expandedScheduleAdIds.add(adId);
    }
  }

  String? extractYouTubeId(String url) {
    final regExp = RegExp(
      r'(?:youtu\.be\/|youtube\.com\/(?:embed\/|v\/|watch\?v=|watch\?.+&v=))([\w-]{11})',
    );
    return regExp.firstMatch(url)?.group(1);
  }
  static const List<String> singleTabOrder = [
    'overview',
    'media_fleet',
    'schedule_budget',
    'payment_qr',
  ];

  String? get prevTabKey {
    final idx = singleTabOrder.indexOf(activeSectionTab.value);
    return idx > 0 ? singleTabOrder[idx - 1] : null;
  }

  String? get nextTabKey {
    final idx = singleTabOrder.indexOf(activeSectionTab.value);
    return (idx >= 0 && idx < singleTabOrder.length - 1) ? singleTabOrder[idx + 1] : null;
  }

  List<NormalizedCampaignMedia> get mediaItems {
    final c = campaign.value;
    final rawList = <CampaignMediaAsset>[];
    if (c.media.isNotEmpty) {
      rawList.addAll(c.media);
    } else if ((c.mediaUrl ?? c.videoUrl ?? '').trim().isNotEmpty) {
      rawList.add(
        CampaignMediaAsset(
          fileUrl: (c.mediaUrl?.trim().isNotEmpty == true) ? c.mediaUrl : c.videoUrl,
          mediaType: c.mediaType ?? (c.videoUrl?.trim().isNotEmpty == true ? 'video' : 'image'),
          resolution: '1920 × 1080',
          durationSec: c.durationPerPlaySec ?? 15,
        ),
      );
    }

    final result = <NormalizedCampaignMedia>[];
    for (int i = 0; i < rawList.length; i++) {
      final m = rawList[i];
      final rawUrl = (m.fileUrl ?? '').trim();
      final fullUrl = ApiConstants.resolveFileUrl(rawUrl);
      final rawType = (m.mediaType ?? 'image').toLowerCase();
      final lowerUrl = rawUrl.toLowerCase();
      final isVideo = rawType == 'video' ||
          lowerUrl.endsWith('.mp4') ||
          lowerUrl.endsWith('.mov') ||
          lowerUrl.endsWith('.webm');
      final isPdf = rawType == 'pdf' || lowerUrl.endsWith('.pdf');
      final isUrl = rawType == 'url' ||
          lowerUrl.contains('youtube.com') ||
          lowerUrl.contains('youtu.be');
      final type = isVideo ? 'Video' : isPdf ? 'PDF' : isUrl ? 'URL' : 'Image';
      final ytId = isUrl ? _extractYouTubeId(rawUrl) : null;

      String sizeText = 'standard_size_label'.tr;
      final sizeBytes = num.tryParse(m.fileSize ?? '');
      if (sizeBytes != null && sizeBytes > 0) {
        sizeText = '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} ${'mb_unit'.tr}';
      } else if (m.fileSize != null && m.fileSize!.trim().isNotEmpty) {
        sizeText = AdvertiserL10n.mediaSize(m.fileSize!);
      }

      final uriName = rawUrl.split('/').where((s) => s.isNotEmpty).isNotEmpty
          ? rawUrl.split('/').where((s) => s.isNotEmpty).last.split('?').first
          : '';

      result.add(
        NormalizedCampaignMedia(
          id: '${m.checksum ?? i}',
          type: type,
          url: fullUrl.isNotEmpty ? fullUrl : rawUrl,
          rawUrl: rawUrl,
          name: uriName.isNotEmpty ? uriName : '${'asset_fallback_prefix'.tr} #${i + 1}',
          size: sizeText,
          resolution: m.resolution?.isNotEmpty == true ? m.resolution! : '1920 × 1080',
          duration: isVideo
              ? '${m.durationSec ?? 15} ${'sec_abbr'.tr}'
              : (isPdf ? 'static_pdf_label'.tr : 'static_image_label'.tr),
          youtubeId: ytId,
          thumbUrl: ytId != null
              ? 'https://img.youtube.com/vi/$ytId/hqdefault.jpg'
              : (type == 'Image' ? (fullUrl.isNotEmpty ? fullUrl : rawUrl) : ''),
        ),
      );
    }
    return result;
  }

  /// Assets not linked to any advertisement inside [CampaignModel.advertisementConfigurations],
  /// matching Admin Panel `CampaignDetailsPage.jsx` (`unlinkedMedia`).
  List<NormalizedCampaignMedia> get unlinkedMediaItems {
    final c = campaign.value;
    if (c.advertisementConfigurations.isEmpty) return mediaItems;

    final linkedUrls = <String>{};
    for (final ad in c.advertisementConfigurations) {
      for (final m in ad.media) {
        final raw = (m.fileUrl ?? '').trim();
        if (raw.isNotEmpty) {
          linkedUrls.add(raw);
          final resolved = ApiConstants.resolveFileUrl(raw);
          if (resolved.isNotEmpty) linkedUrls.add(resolved);
        }
      }
    }

    return mediaItems
        .where((item) => !linkedUrls.contains(item.rawUrl) && !linkedUrls.contains(item.url))
        .toList();
  }

  String? _extractYouTubeId(String url) {
    final regExp = RegExp(
      r'(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?|shorts)\/|.*[?&]v=)|youtu\.be\/)([^"&?\/\s]{11})',
      caseSensitive: false,
    );
    return regExp.firstMatch(url)?.group(1);
  }

  String get effectiveQrCode {
    final c = campaign.value;
    if (c.qrCode != null && c.qrCode!.trim().isNotEmpty) return c.qrCode!.trim();
    if (c.promoCode != null && c.promoCode!.trim().isNotEmpty) return c.promoCode!.trim();
    return 'VMX-QR-${c.code ?? c.id}';
  }

  String get qrTrackingUrl => '${ApiConstants.baseUrl}/qr/$effectiveQrCode';

  String get checkoutPaymentUrl {
    final c = campaign.value;
    final origin = ApiConstants.baseUrl.replaceAll(RegExp(r'/api/v1/?$'), '');
    final token = (c.paymentToken != null && c.paymentToken!.trim().isNotEmpty) ? c.paymentToken! : 'token';
    return '$origin/campaigns/${c.id}/pay?token=$token';
  }

  bool get isPaymentApproved =>
      campaign.value.isApproved ||
      campaign.value.isLive ||
      campaign.value.isPaused ||
      campaign.value.isPaid;

  String formatInr(num amount) => '₹ ${NumberFormat('#,##,##0.##', 'en_IN').format(amount)}';

  String formatDisplayDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '—';
    final d = DateTime.tryParse(rawDate);
    if (d == null) return rawDate.split('T').first;
    return AdvertiserL10n.formatDate(d);
  }

  String formatDisplayDateTime(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '—';
    final d = DateTime.tryParse(rawDate);
    if (d == null) return rawDate;
    return AdvertiserL10n.formatDateTime(d);
  }

  String getRepeatLabel(String preset) {
    switch (preset) {
      case 'Daily':
        return 'preset_daily'.tr;
      case 'Weekdays':
        return 'preset_weekdays'.tr;
      case 'Weekends':
        return 'preset_weekends'.tr;
      case 'Custom':
        return 'preset_custom'.tr;
      default:
        return preset;
    }
  }

  String getDayLabel(String day) {
    switch (day) {
      case 'Mon':
        return 'day_mon'.tr;
      case 'Tue':
        return 'day_tue'.tr;
      case 'Wed':
        return 'day_wed'.tr;
      case 'Thu':
        return 'day_thu'.tr;
      case 'Fri':
        return 'day_fri'.tr;
      case 'Sat':
        return 'day_sat'.tr;
      case 'Sun':
        return 'day_sun'.tr;
      default:
        return day;
    }
  }

  String getEdgeStatusLabel(String? rawStatus) {
    final normalized = (rawStatus ?? 'offline').trim().toLowerCase();
    if (normalized == 'online') return 'online_status'.tr;
    if (normalized == 'offline' || normalized.isEmpty) return 'offline_status'.tr;
    return rawStatus!;
  }

  Future<void> copyToClipboard(String value, String successMessage) async {
    await Clipboard.setData(ClipboardData(text: value));
    Get.snackbar(
      'success'.tr,
      successMessage,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> openExternalUrl(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return;
    final uri = Uri.tryParse(trimmed);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> shareViaWhatsApp() async {
    final c = campaign.value;
    final cleanPhone = (smsPhoneController.text.isNotEmpty ? smsPhoneController.text : (c.clientPhone ?? ''))
        .replaceAll(RegExp(r'[^0-9]'), '');
    final waPhone = cleanPhone.length == 10 ? '91$cleanPhone' : cleanPhone;
    final msg = Uri.encodeComponent(
      'wa_payment_share_msg'.trParams({
        'name': c.clientName ?? 'customer_fallback'.tr,
        'amount': formatInr(c.effectiveTotalBudget),
        'title': c.displayTitle,
        'url': checkoutPaymentUrl,
      }),
    );
    final url = waPhone.isNotEmpty
        ? 'https://api.whatsapp.com/send?phone=$waPhone&text=$msg'
        : 'https://api.whatsapp.com/send?text=$msg';
    await openExternalUrl(url);
  }

  final RxInt qrScans = 0.obs;
  final RxInt vmovexaLeads = 0.obs;
  final RxDouble qrConversion = 0.0.obs;

  final RxBool isLoading = false.obs;
  final RxBool isActionLoading = false.obs;
  final RxList<CampaignReviewModel> reviews = <CampaignReviewModel>[].obs;
  final Rx<CampaignReviewsData?> reviewsData = Rx<CampaignReviewsData?>(null);
  final RxMap<String, dynamic> mqttStatus = <String, dynamic>{}.obs;

  // Share Payment Dialog Form Controllers
  final smsPhoneController = TextEditingController();
  final emailInvoiceController = TextEditingController();
  final RxBool isSharingPayment = false.obs;

  AdvertiserService get _service => AdvertiserService.to;

  @override
  void onInit() {
    super.onInit();
    String? initialId;
    final dynamic arg = Get.arguments;
    if (arg is CampaignModel) {
      campaign = arg.obs;
      initialId = arg.id;
    } else if (arg is Map && arg['campaign'] is CampaignModel) {
      campaign = (arg['campaign'] as CampaignModel).obs;
      initialId = (arg['campaign'] as CampaignModel).id;
    } else if (arg is Map && (arg['id'] != null || arg['campaignId'] != null)) {
      initialId = (arg['id'] ?? arg['campaignId']).toString();
      campaign = CampaignModel(id: initialId, title: 'loading'.tr, status: 'loading').obs;
    } else if (arg is String && arg.isNotEmpty) {
      initialId = arg;
      campaign = CampaignModel(id: initialId, title: 'loading'.tr, status: 'loading').obs;
    } else {
      campaign = CampaignModel(id: '', title: '', status: '').obs;
      isNotFound.value = true;
    }

    _syncFormDefaults();

    // Bind stats if available on campaign model
    if (campaign.value.stats != null) {
      qrScans.value = campaign.value.stats!.qrScans;
      vmovexaLeads.value = campaign.value.stats!.leads;
      qrConversion.value = campaign.value.stats!.conversionRate;
    }

    if (initialId != null && initialId.isNotEmpty) {
      refreshCampaignDetails();
    }
  }

  void _syncFormDefaults() {
    smsPhoneController.text = campaign.value.clientPhone ?? '';
    emailInvoiceController.text = campaign.value.clientEmail ?? '';
  }

  void setSectionTab(String tab) {
    activeSectionTab.value = tab;
  }

  /// GET /api/v1/campaigns/:id
  Future<void> refreshCampaignDetails() async {
    if (campaign.value.id.isEmpty) return;
    isLoading.value = true;
    try {
      final res = await _service.getCampaignById(campaign.value.id);
      if (res.success && res.data != null) {
        campaign.value = res.data!;
        isNotFound.value = false;
        _syncFormDefaults();
        if (campaign.value.stats != null) {
          qrScans.value = campaign.value.stats!.qrScans;
          vmovexaLeads.value = campaign.value.stats!.leads;
          qrConversion.value = campaign.value.stats!.conversionRate;
        }
      }

      // Fetch reviews (structured summary + comments) and MQTT status
      try {
        final revDataRes = await _service.getCampaignReviewsData(campaign.value.id);
        if (revDataRes.success && revDataRes.data != null) {
          reviewsData.value = revDataRes.data;
        }
      } catch (_) {}

      final reviewsRes = await _service.getCampaignReviews(campaign.value.id);
      if (reviewsRes.success && reviewsRes.data != null) {
        reviews.assignAll(reviewsRes.data!);
      }

      try {
        final mqttRes = await _service.getMqttStatus();
        if (mqttRes.success && mqttRes.data != null) {
          mqttStatus.assignAll(mqttRes.data!);
        }
      } catch (_) {}

      // Fetch live analytics metrics if stats are 0
      if (qrScans.value == 0) {
        try {
          final analyticsRes = await _service.getCampaignAnalyticsMap(campaign.value.id);
          if (analyticsRes.success && analyticsRes.data != null) {
            final a = analyticsRes.data!;
            final scans = int.tryParse((a['totalScans'] ?? a['qrScans'] ?? a['scans'])?.toString() ?? '0') ?? 0;
            final leads = int.tryParse(a['leads']?.toString() ?? '0') ?? (scans > 0 ? (scans * 0.22).round() : 0);
            final conv = double.tryParse(a['conversionRate']?.toString() ?? '0') ?? (scans > 0 ? ((leads / scans) * 100) : 0.0);
            if (scans > 0) qrScans.value = scans;
            if (leads > 0) vmovexaLeads.value = leads;
            if (conv > 0) qrConversion.value = double.parse(conv.toStringAsFixed(1));
          }
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('Error refreshing campaign details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// POST /api/v1/campaigns/:id/submit
  Future<void> submitCampaign() async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      final res = await _service.submitCampaign(campaign.value.id);
      if (res.success) {
        Get.snackbar('success'.tr, 'campaign_submitted_review_msg'.tr,
            backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
        await refreshCampaignDetails();
      } else {
        Get.snackbar('error_title'.tr, res.message ?? 'campaign_submit_failed_msg'.tr,
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      debugPrint('Error submitting campaign: $e');
    } finally {
      isActionLoading.value = false;
    }
  }

  /// POST /api/v1/campaigns/:id/start
  Future<void> startCampaign() async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      final res = await _service.startCampaign(campaign.value.id);
      if (res.success) {
        Get.snackbar('success'.tr, 'campaign_started_live_msg'.tr,
            backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
        await refreshCampaignDetails();
      } else {
        Get.snackbar('error_title'.tr, res.message ?? 'campaign_start_failed'.tr,
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      debugPrint('Error starting campaign: $e');
    } finally {
      isActionLoading.value = false;
    }
  }

  /// POST /api/v1/campaigns/:id/stop
  Future<void> pauseCampaign() async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      final res = await _service.stopCampaign(campaign.value.id);
      if (res.success) {
        Get.snackbar('success'.tr, 'campaign_paused_msg'.tr,
            backgroundColor: const Color(0xFFF97316), colorText: Colors.white);
        await refreshCampaignDetails();
      } else {
        Get.snackbar('error_title'.tr, res.message ?? 'campaign_pause_failed'.tr,
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      debugPrint('Error pausing campaign: $e');
    } finally {
      isActionLoading.value = false;
    }
  }

  /// POST /api/v1/campaigns/:id/end
  Future<void> endCampaign() async {
    if (isActionLoading.value) return;
    isActionLoading.value = true;
    try {
      final res = await _service.endCampaign(campaign.value.id);
      if (res.success) {
        Get.snackbar('success'.tr, 'campaign_completed_stopped_msg'.tr,
            backgroundColor: const Color(0xFF3B82F6), colorText: Colors.white);
        await refreshCampaignDetails();
      } else {
        Get.snackbar('error_title'.tr, res.message ?? 'campaign_complete_failed'.tr,
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      debugPrint('Error ending campaign: $e');
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> confirmEndCampaign() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text('end_campaign_broadcast_title'.tr,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
            '${campaign.value.displayTitle}: ${'end_campaign_confirm_desc'.tr}',
            style: const TextStyle(color: Color(0xFF94A3B8))),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('end_broadcast'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await endCampaign();
    }
  }

  /// DELETE /api/v1/campaigns/:id
  Future<void> confirmDeleteCampaign() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text('delete_campaign'.tr,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
            'delete_campaign_confirm_desc'.tr,
            style: const TextStyle(color: Color(0xFF94A3B8))),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('delete'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final res = await _service.deleteCampaign(campaign.value.id);
      if (res.success) {
        Get.back();
        Get.snackbar('success'.tr, 'campaign_deleted_msg'.tr,
            backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
      } else {
        Get.snackbar('error_title'.tr, res.message ?? 'campaign_delete_failed'.tr,
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    }
  }

  /// Navigation to Edit
  void goToEdit() {
    Get.toNamed(Routes.CREATE_CAMPAIGN, arguments: {'campaign': campaign.value, 'isEdit': true})
        ?.then((_) => refreshCampaignDetails());
  }

  /// Navigation to Analytics
  void goToAnalytics() {
    Get.toNamed(Routes.CAMPAIGN_ANALYTICS, arguments: campaign.value)
        ?.then((_) => refreshCampaignDetails());
  }

  /// Navigation to Record Offline Payment
  void goToRecordOfflinePayment() {
    Get.toNamed(Routes.RECORD_OFFLINE_PAYMENT, arguments: campaign.value)
        ?.then((_) => refreshCampaignDetails());
  }

  /// POST /api/v1/campaigns/:id/share-payment-link
  Future<void> sharePaymentLink({required String channel, required String recipient}) async {
    if (recipient.trim().isEmpty) {
      Get.snackbar('required_label'.tr, 'payment_link_channel_prompt'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return;
    }

    isSharingPayment.value = true;
    try {
      final payload = {
        'channel': channel,
        if (channel == 'sms') 'recipientPhone': recipient.trim(),
        if (channel == 'email') 'recipientEmail': recipient.trim(),
      };
      final res = await _service.sharePaymentLink(campaign.value.id, payload);
      final msg = (res.message != null && res.message!.trim().isNotEmpty) ? res.message!.trim() : null;
      if (res.success) {
        Get.back(); // close modal if open
        Get.snackbar('payment_link_sent_title'.tr, msg ?? 'payment_link_queued_msg'.tr,
            backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
      } else {
        Get.snackbar('error_title'.tr, msg ?? 'payment_link_send_failed'.tr,
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('error_title'.tr, '${'error_unexpected'.tr}: $e',
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    } finally {
      isSharingPayment.value = false;
    }
  }

  /// Shows the share checkout link modal
  void showSharePaymentModal() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF1E293B),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text('share_checkout_link'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // SMS Option
              Text('send_sms_checkout_link'.tr,
                  style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: TextField(
                        controller: smsPhoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'enter_client_mobile_hint'.tr,
                          hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                          border: InputBorder.none,
                          prefixIcon: const Icon(Icons.phone_iphone_rounded, size: 16, color: Color(0xFF60A5FA)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => sharePaymentLink(channel: 'sms', recipient: smsPhoneController.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    child: Text('send_sms'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Email Option
              Text('send_email_invoice_checkout'.tr,
                  style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: TextField(
                        controller: emailInvoiceController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'enter_client_email_hint'.tr,
                          hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                          border: InputBorder.none,
                          prefixIcon: const Icon(Icons.mail_outline_rounded, size: 16, color: Color(0xFF8B5CF6)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => sharePaymentLink(channel: 'email', recipient: emailInvoiceController.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C3AED),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    child: Text('send_email'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Copy Checkout URL + Share Directly via WhatsApp (matches CampaignDetailsPage.jsx)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => copyToClipboard(checkoutPaymentUrl, 'checkout_link_copied_msg'.tr),
                      icon: const Icon(Icons.copy_rounded, size: 15, color: Color(0xFF60A5FA)),
                      label: Text(
                        'copy_link_btn'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF334155)),
                        backgroundColor: const Color(0xFF0F172A),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: shareViaWhatsApp,
                      icon: const Icon(Icons.chat_rounded, size: 15, color: Colors.white),
                      label: Text(
                        'share_via_whatsapp_btn'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

