// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../controllers/campaign_details_controller.dart';
// import '../../../../../widgets/custom_back_button.dart';
// import '../../../../../widgets/custom_button.dart';
// import '../../../../../theme/app_colors.dart';
// import 'package:vmovexa/app/theme/app_theme.dart';
// import 'package:vmovexa/app/data/models/campaign_model.dart';
//
// class CampaignDetailsView extends GetView<CampaignDetailsController> {
//   const CampaignDetailsView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: SafeArea(
//         child: Column(
//           children: [
//             // Top Bar
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//               child: Row(
//                 children: [
//                   const CustomBackButton(),
//                   const Expanded(
//                     child: Center(
//                       child: Text(
//                         'Campaign Details',
//                         style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
//                     onPressed: () => controller.refreshCampaignDetails(),
//                     tooltip: 'Refresh',
//                   ),
//                 ],
//               ),
//             ),
//
//             Expanded(
//               child: Obx(() {
//                 if (controller.isLoading.value) {
//                   return const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6)));
//                 }
//
//                 final c = controller.campaign.value;
//
//                 return SingleChildScrollView(
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                   physics: const BouncingScrollPhysics(),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Header Meta Card
//                       _buildHeaderBanner(c),
//                       const SizedBox(height: 16),
//
//                       // Quick Action Buttons
//                       _buildQuickActionButtons(c),
//                       const SizedBox(height: 18),
//
//                       // 4 Section Navigation Tabs
//                       _buildSectionTabs(),
//                       const SizedBox(height: 16),
//
//                       // Dynamic Tab Body
//                       Obx(() {
//                         switch (controller.activeSectionTab.value) {
//                           case 'media_fleet':
//                             return _buildMediaFleetSection(c);
//                           case 'schedule_budget':
//                             return _buildScheduleBudgetSection(c);
//                           case 'payment_qr':
//                             return _buildPaymentQrSection(c);
//                           case 'overview':
//                           default:
//                             return _buildOverviewSection(c);
//                         }
//                       }),
//
//                       const SizedBox(height: 32),
//                     ],
//                   ),
//                 );
//               }),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ==========================================================
//   // HEADER BANNER & ACTION ROW
//   // ==========================================================
//   Widget _buildHeaderBanner(CampaignModel c) {
//     final statusColor = c.statusColor;
//     final isPaid = c.paymentBreakdown != null;
//
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.cardBg,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.cardBorder, width: 1.2),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             height: 3.5,
//             width: double.infinity,
//             decoration: const BoxDecoration(
//               gradient: AppTheme.primaryGradient,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF1E293B),
//                         borderRadius: BorderRadius.circular(6),
//                         border: Border.all(color: AppColors.cardBorder),
//                       ),
//                       child: Text(
//                         c.id.isNotEmpty ? (c.id.startsWith('CMP-') ? c.id : '#${c.id}') : '#CMP',
//                         style: const TextStyle(
//                           color: Colors.white70,
//                           fontFamily: 'monospace',
//                           fontSize: 11,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                           decoration: BoxDecoration(
//                             color: statusColor.withOpacity(0.12),
//                             borderRadius: BorderRadius.circular(6),
//                             border: Border.all(color: statusColor.withOpacity(0.4)),
//                           ),
//                           child: Text(
//                             c.status.toUpperCase(),
//                             style: TextStyle(
//                               color: statusColor,
//                               fontSize: 9.5,
//                               fontWeight: FontWeight.bold,
//                               letterSpacing: 0.5,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 6),
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                           decoration: BoxDecoration(
//                             color: (isPaid ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withOpacity(0.12),
//                             borderRadius: BorderRadius.circular(6),
//                             border: Border.all(
//                                 color: (isPaid ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withOpacity(0.4)),
//                           ),
//                           child: Text(
//                             isPaid ? 'PAID' : 'UNPAID',
//                             style: TextStyle(
//                               color: isPaid ? const Color(0xFF34D399) : const Color(0xFFF87171),
//                               fontSize: 9.5,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   c.displayTitle,
//                   style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 4),
//                 Row(
//                   children: [
//                     Text(
//                       c.brandName?.isNotEmpty == true ? c.brandName! : c.displayClient,
//                       style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
//                     ),
//                     if (c.clientName != null && c.clientName!.isNotEmpty) ...[
//                       const SizedBox(width: 8),
//                       const Text('·', style: TextStyle(color: AppColors.textMuted)),
//                       const SizedBox(width: 8),
//                       Text('Client: ${c.clientName}',
//                           style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 11, fontWeight: FontWeight.bold)),
//                     ],
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildQuickActionButtons(CampaignModel c) {
//     final isRunning = c.isLive;
//     final isPaused = c.isPaused;
//     final isApproved = c.status.toLowerCase() == 'approved';
//     final isEditable = ['draft', 'pending_approval', 'rejected', 'pending'].contains(c.status.toLowerCase());
//
//     return Wrap(
//       spacing: 8,
//       runSpacing: 8,
//       children: [
//         if (isApproved)
//           CustomButton(
//             width: 150,
//             height: 38,
//             text: 'Start Broadcast',
//             isGradient: true,
//             onTap: controller.startCampaign,
//             prefixIcon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
//           ),
//         if (isRunning)
//           SizedBox(
//             width: 140,
//             height: 38,
//             child: ElevatedButton.icon(
//               onPressed: controller.pauseCampaign,
//               icon: const Icon(Icons.pause_rounded, color: Colors.white, size: 16),
//               label: const Text('Pause Ad', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFFF59E0B),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               ),
//             ),
//           ),
//         if (isPaused)
//           SizedBox(
//             width: 140,
//             height: 38,
//             child: ElevatedButton.icon(
//               onPressed: controller.startCampaign,
//               icon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
//               label: const Text('Resume Ad', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF10B981),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               ),
//             ),
//           ),
//         if (isRunning || isPaused)
//           SizedBox(
//             width: 140,
//             height: 38,
//             child: ElevatedButton.icon(
//               onPressed: controller.confirmEndCampaign,
//               icon: const Icon(Icons.stop_rounded, color: Colors.white, size: 16),
//               label: const Text('End Broadcast', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFFEF4444),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               ),
//             ),
//           ),
//         if (isEditable)
//           SizedBox(
//             width: 130,
//             height: 38,
//             child: OutlinedButton.icon(
//               onPressed: controller.goToEdit,
//               icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 15),
//               label: const Text('Edit', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
//               style: OutlinedButton.styleFrom(
//                 side: const BorderSide(color: AppColors.cardBorder),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               ),
//             ),
//           ),
//         SizedBox(
//           width: 145,
//           height: 38,
//           child: ElevatedButton.icon(
//             onPressed: controller.goToAnalytics,
//             icon: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 16),
//             label: const Text('View Analytics', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF6366F1),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//             ),
//           ),
//         ),
//         if (isEditable)
//           SizedBox(
//             width: 110,
//             height: 38,
//             child: OutlinedButton.icon(
//               onPressed: controller.confirmDeleteCampaign,
//               icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 15),
//               label: const Text('Delete', style: TextStyle(color: Color(0xFFEF4444), fontSize: 11, fontWeight: FontWeight.bold)),
//               style: OutlinedButton.styleFrom(
//                 side: const BorderSide(color: Color(0xFFEF4444)),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               ),
//             ),
//           ),
//       ],
//     );
//   }
//
//   // ==========================================================
//   // 4 SECTION NAVIGATION TABS
//   // ==========================================================
//   // Widget _buildSectionTabs() {
//   //   final tabs = [
//   //     {'key': 'overview', 'label': 'Overview & Client'},
//   //     {'key': 'media_fleet', 'label': 'Media & Fleet'},
//   //     {'key': 'schedule_budget', 'label': 'Schedule & Budget'},
//   //     {'key': 'payment_qr', 'label': 'Payment & QR'},
//   //   ];
//   //
//   //   return SizedBox(
//   //     height: 38,
//   //     child: ListView.builder(
//   //       scrollDirection: Axis.horizontal,
//   //       itemCount: tabs.length,
//   //       itemBuilder: (context, idx) {
//   //         final t = tabs[idx];
//   //         final isSelected = controller.activeSectionTab.value == t['key'];
//   //         return GestureDetector(
//   //           onTap: () => controller.setSectionTab(t['key']!),
//   //           child: Container(
//   //             margin: const EdgeInsets.only(right: 8),
//   //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//   //             decoration: BoxDecoration(
//   //               gradient: isSelected ? AppTheme.primaryGradient : null,
//   //               color: isSelected ? null : AppColors.cardBg,
//   //               borderRadius: BorderRadius.circular(10),
//   //               border: Border.all(color: isSelected ? Colors.transparent : AppColors.cardBorder, width: 1),
//   //             ),
//   //             child: Center(
//   //               child: Text(
//   //                 t['label']!,
//   //                 style: TextStyle(
//   //                   color: isSelected ? Colors.white : AppColors.textSecondary,
//   //                   fontSize: 11,
//   //                   fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
//   //                 ),
//   //               ),
//   //             ),
//   //           ),
//   //         );
//   //       },
//   //     ),
//   //   );
//   // }
//   Widget _buildSectionTabs() {
//     final tabs = [
//       {'key': 'overview', 'label': 'Overview & Client'},
//       {'key': 'media_fleet', 'label': 'Media & Fleet'},
//       {'key': 'schedule_budget', 'label': 'Schedule & Budget'},
//       {'key': 'payment_qr', 'label': 'Payment & QR'},
//     ];
//
//     return SizedBox(
//       height: 38,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         itemCount: tabs.length,
//         itemBuilder: (context, idx) {
//           final t = tabs[idx];
//
//           // Obx wraps each tab so the Rx value is read inside its own builder
//           return Obx(() {
//             final isSelected = controller.activeSectionTab.value == t['key'];
//
//             return GestureDetector(
//               onTap: () => controller.setSectionTab(t['key']!),
//               child: Container(
//                 margin: const EdgeInsets.only(right: 8),
//                 padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//                 decoration: BoxDecoration(
//                   gradient: isSelected ? AppTheme.primaryGradient : null,
//                   color: isSelected ? null : AppColors.cardBg,
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(
//                     color: isSelected ? Colors.transparent : AppColors.cardBorder,
//                     width: 1,
//                   ),
//                 ),
//                 child: Center(
//                   child: Text(
//                     t['label']!,
//                     style: TextStyle(
//                       color: isSelected ? Colors.white : AppColors.textSecondary,
//                       fontSize: 11,
//                       fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           });
//         },
//       ),
//     );
//   }
//   // ==========================================================
//   // TAB 1: OVERVIEW & CLIENT DETAILS
//   // ==========================================================
//   Widget _buildOverviewSection(CampaignModel c) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // 1A. Campaign Information
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppColors.cardBg,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: AppColors.cardBorder),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Row(
//                 children: [
//                   Icon(Icons.info_outline_rounded, color: Color(0xFF8B5CF6), size: 16),
//                   SizedBox(width: 8),
//                   Text('Campaign Information',
//                       style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               _buildTwoColInfo('Campaign Name', c.displayTitle, 'Brand / Company', c.brandName ?? 'Commercial'),
//               const SizedBox(height: 10),
//               _buildTwoColInfo('Campaign Type', c.type ?? 'Commercial DOOH', 'Category', c.category ?? 'Retail'),
//               const SizedBox(height: 10),
//               _buildTwoColInfo('Objective', c.targetAudience ?? 'Brand Awareness', 'Created At', c.createdAt?.split('T').first ?? '—'),
//               if (c.description != null && c.description!.trim().isNotEmpty) ...[
//                 const SizedBox(height: 14),
//                 const Text('Brief / Description', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
//                 const SizedBox(height: 4),
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF0F172A),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: AppColors.cardBorder),
//                   ),
//                   child: Text(
//                     c.description!,
//                     style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.4),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // 1B. Customer / Client Information Card
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: const Color(0xFF1E293B).withOpacity(0.5),
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Row(
//                     children: [
//                       Icon(Icons.person_outline_rounded, color: Color(0xFF60A5FA), size: 16),
//                       SizedBox(width: 8),
//                       Text('Customer / Client Details',
//                           style: TextStyle(color: Color(0xFF93C5FD), fontSize: 13, fontWeight: FontWeight.bold)),
//                     ],
//                   ),
//                   // Container(
//                   //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                   //   decoration: BoxDecoration(
//                   //     color: const Color(0xFF3B82F6).withOpacity(0.15),
//                   //     borderRadius: BorderRadius.circular(6),
//                   //   ),
//                   //   child: const Text('Payment Link Recipient',
//                   //       style: TextStyle(color: Color(0xFF93C5FD), fontSize: 9, fontWeight: FontWeight.bold)),
//                   // ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               _buildTwoColInfo('Contact Person', c.clientName ?? '—', 'Company Name', c.clientCompany ?? '—'),
//               const SizedBox(height: 10),
//               _buildTwoColInfo(
//                 'Mobile Phone (SMS)',
//                 c.clientPhone ?? '—',
//                 'Email Address (Invoice)',
//                 c.clientEmail ?? '—',
//                 isPhone: c.clientPhone != null,
//                 isEmail: c.clientEmail != null,
//               ),
//               const SizedBox(height: 10),
//               _buildTwoColInfo(
//                 'City & State',
//                 [c.clientCity, c.clientState].whereType<String>().where((s) => s.isNotEmpty).join(', ').isEmpty
//                     ? '—'
//                     : [c.clientCity, c.clientState].whereType<String>().where((s) => s.isNotEmpty).join(', '),
//                 'Pincode',
//                 c.clientPincode ?? '—',
//               ),
//               const SizedBox(height: 10),
//               const Text('Billing Address', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
//               const SizedBox(height: 3),
//               Text(c.clientAddress ?? '—',
//                   style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ==========================================================
//   // TAB 2: MEDIA & FLEET TARGETING
//   // ==========================================================
//   Widget _buildMediaFleetSection(CampaignModel c) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // 2A. Creative Assets Gallery / Preview
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppColors.cardBg,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: AppColors.cardBorder),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Row(
//                 children: [
//                   Icon(Icons.video_collection_outlined, color: Color(0xFF8B5CF6), size: 16),
//                   SizedBox(width: 8),
//                   Text('Creative Media Assets',
//                       style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               Container(
//                 height: 160,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF0F172A),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: AppColors.cardBorder),
//                 ),
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         (c.mediaType ?? '').toLowerCase().contains('video')
//                             ? Icons.play_circle_fill_rounded
//                             : Icons.image_rounded,
//                         color: const Color(0xFF8B5CF6),
//                         size: 48,
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Format: ${(c.mediaType ?? 'Video').toUpperCase()}',
//                         style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
//                       ),
//                       if (c.videoUrl != null && c.videoUrl!.isNotEmpty)
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//                           child: Text(
//                             c.videoUrl!,
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                             style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // 2B. Targeted Transit Inventory
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppColors.cardBg,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: AppColors.cardBorder),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Row(
//                     children: [
//                       Icon(Icons.directions_bus_outlined, color: Color(0xFF10B981), size: 16),
//                       SizedBox(width: 8),
//                       Text('Targeted Fleet & Screens',
//                           style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
//                     ],
//                   ),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF10B981).withOpacity(0.15),
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Text(
//                       '${c.screensCount} Screens Total',
//                       style: const TextStyle(color: Color(0xFF34D399), fontSize: 9.5, fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//
//               if (c.targets.isEmpty)
//                 const Padding(
//                   padding: EdgeInsets.symmetric(vertical: 12),
//                   child: Center(
//                     child: Text('All city transit routes selected across fleet network',
//                         style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
//                   ),
//                 )
//               else
//                 ListView.builder(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   itemCount: c.targets.length,
//                   itemBuilder: (context, idx) {
//                     final target = c.targets[idx];
//                     return Container(
//                       margin: const EdgeInsets.only(bottom: 8),
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF0F172A),
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: AppColors.cardBorder),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Row(
//                             children: [
//                               const Icon(Icons.route_outlined, size: 16, color: Color(0xFF8B5CF6)),
//                               const SizedBox(width: 8),
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     target.fleetName ?? 'City Transit Route #${idx + 1}',
//                                     style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
//                                   ),
//                                   if (target.city != null && target.city!.isNotEmpty)
//                                     Text(target.city!, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
//                                 ],
//                               ),
//                             ],
//                           ),
//                           Text('${target.screensCount} Screens',
//                               style: const TextStyle(color: Color(0xFFC4B5FD), fontSize: 10, fontWeight: FontWeight.bold)),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ==========================================================
//   // TAB 3: SCHEDULE & BUDGET BREAKDOWN
//   // ==========================================================
//   Widget _buildScheduleBudgetSection(CampaignModel c) {
//     final pb = c.paymentBreakdown;
//     final baseAmount = pb != null && pb['baseAmount'] != null
//         ? double.tryParse(pb['baseAmount'].toString()) ?? (c.rawBudget ?? 0.0)
//         : (c.rawBudget ?? 0.0);
//     final items = pb != null && pb['items'] is List ? (pb['items'] as List) : [];
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // 3A. Broadcast Schedule
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppColors.cardBg,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: AppColors.cardBorder),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Row(
//                 children: [
//                   Icon(Icons.calendar_today_outlined, color: Color(0xFF3B82F6), size: 16),
//                   SizedBox(width: 8),
//                   Text('Broadcast Schedule & Airtime Window',
//                       style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               _buildTwoColInfo('Flight Dates', c.dateRangeText, 'Duration', '${c.durationDays ?? 14} Days'),
//               const SizedBox(height: 10),
//               _buildTwoColInfo(
//                 'Operating Window',
//                 '${c.slot?.startTime ?? '08:00'} - ${c.slot?.endTime ?? '22:00'}',
//                 'Active Days',
//                 c.slot?.activeDays.isNotEmpty == true ? c.slot!.activeDays.join(', ') : 'Daily (All 7 Days)',
//               ),
//               const SizedBox(height: 14),
//
//               // Visual 24-hr Airtime Window Bar
//               const Text('Active Daily Airtime Visualizer (24-Hour Day)',
//                   style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
//               const SizedBox(height: 6),
//               Container(
//                 height: 8,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF0F172A),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Row(
//                   children: [
//                     const Spacer(flex: 8),
//                     Expanded(
//                       flex: 14,
//                       child: Container(
//                         decoration: BoxDecoration(
//                           gradient: AppTheme.primaryGradient,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                       ),
//                     ),
//                     const Spacer(flex: 2),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 4),
//               const Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text('00:00 (Night)', style: TextStyle(color: AppColors.textMuted, fontSize: 8)),
//                   Text('08:00 - 22:00 (Active)', style: TextStyle(color: Color(0xFF8B5CF6), fontSize: 8, fontWeight: FontWeight.bold)),
//                   Text('24:00 (Midnight)', style: TextStyle(color: AppColors.textMuted, fontSize: 8)),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // 3B. Budget & Itemized Tax Invoice Breakdown
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppColors.cardBg,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: AppColors.cardBorder),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Row(
//                     children: [
//                       Icon(Icons.receipt_long_outlined, color: Color(0xFF10B981), size: 16),
//                       SizedBox(width: 8),
//                       Text('Budget & Invoice Breakdown',
//                           style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
//                     ],
//                   ),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF10B981).withOpacity(0.15),
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Text(
//                       'Pay:${c.budget}',
//                       // 'Payable: ${c.budget}',
//                       style: const TextStyle(color: Color(0xFF34D399), fontSize: 10, fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//
//               // Base amount row
//               _buildBreakdownRow('Campaign Base Budget', '₹ ${baseAmount.toStringAsFixed(0)}', isBold: true),
//               const Divider(color: AppColors.cardBorder, height: 16),
//
//               // Itemized rows from backend
//               if (items.isNotEmpty)
//                 ...items.map((it) {
//                   if (it is! Map) return const SizedBox.shrink();
//                   final label = it['label']?.toString() ?? 'Fee';
//                   final amt = double.tryParse(it['amount']?.toString() ?? '0') ?? 0.0;
//                   final type = it['type']?.toString() ?? 'charge';
//                   final isDiscount = type == 'discount';
//                   return Padding(
//                     padding: const EdgeInsets.only(bottom: 8),
//                     child: _buildBreakdownRow(
//                       label,
//                       '${isDiscount ? '- ' : '+ '}₹ ${amt.toStringAsFixed(0)}',
//                       isNegative: isDiscount,
//                     ),
//                   );
//                 })
//               else ...[
//                 _buildBreakdownRow('Central GST (CGST 9%)', '+ ₹ ${(baseAmount * 0.09).toStringAsFixed(0)}'),
//                 const SizedBox(height: 8),
//                 _buildBreakdownRow('State GST (SGST 9%)', '+ ₹ ${(baseAmount * 0.09).toStringAsFixed(0)}'),
//               ],
//
//               const Divider(color: AppColors.cardBorder, height: 20),
//               _buildBreakdownRow('Total Amount Payable', c.budget, isBold: true, highlightColor: Colors.white),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ==========================================================
//   // TAB 4: PAYMENT & QR ATTRIBUTION
//   // ==========================================================
//   Widget _buildPaymentQrSection(CampaignModel c) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // 4A. Payment Status & Share Checkout Link
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppColors.cardBg,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: AppColors.cardBorder),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Row(
//                     children: [
//                       Icon(Icons.payment_outlined, color: Color(0xFF6366F1), size: 16),
//                       SizedBox(width: 8),
//                       Text('Payment Status & Checkout Token',
//                           style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
//                     ],
//                   ),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                     decoration: BoxDecoration(
//                       color: (c.paymentBreakdown != null ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withOpacity(0.15),
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Text(
//                       c.paymentBreakdown != null ? 'PAID' : 'UNPAID',
//                       style: TextStyle(
//                         color: c.paymentBreakdown != null ? const Color(0xFF34D399) : const Color(0xFFF87171),
//                         fontSize: 9.5,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'Checkout Token: ${c.id.isNotEmpty ? c.id : 'VMX-TOKEN-AUTO'}',
//                 style: const TextStyle(color: Colors.white70, fontFamily: 'monospace', fontSize: 11),
//               ),
//               const SizedBox(height: 14),
//               CustomButton(
//                 width: double.infinity,
//                 height: 42,
//                 text: 'Share Payment Checkout Link',
//                 isGradient: true,
//                 onTap: controller.showSharePaymentModal,
//               ),
//               if (c.paymentStatus.toLowerCase() != 'paid') ...[
//                 const SizedBox(height: 10),
//                 CustomButton(
//                   width: double.infinity,
//                   height: 42,
//                   text: 'Record Offline Payment (UTR)',
//                   isGradient: false,
//                   isOutlined: true,
//                   onTap: controller.showOfflinePaymentModal,
//                 ),
//               ],
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // 4B. QR Attribution Metrics
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppColors.cardBg,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: AppColors.cardBorder),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Row(
//                 children: [
//                   Icon(Icons.qr_code_2_rounded, color: Color(0xFF10B981), size: 16),
//                   SizedBox(width: 8),
//                   Text('Dynamic QR Lead Attribution',
//                       style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(10),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Icon(Icons.qr_code_rounded, size: 48, color: Colors.black),
//                   ),
//                   const SizedBox(width: 14),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Code: ${c.promoCode?.isNotEmpty == true ? c.promoCode! : 'VMX-QR-${c.id}'}',
//                           style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Redirect: ${c.qrRedirectUrl ?? 'https://vmovexa.com/ad/${c.id}'}',
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               const Divider(color: AppColors.cardBorder, height: 1),
//               const SizedBox(height: 12),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   _buildMetricStat('QR Scans', '${controller.qrScans.value}'),
//                   _buildMetricStat('Leads Generated', '${controller.vmovexaLeads.value}'),
//                   _buildMetricStat('Conversion', '${controller.qrConversion.value}%'),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 16),
//
//         // 4C. Customer Reviews & Ratings
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppColors.cardBg,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: AppColors.cardBorder),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Row(
//                     children: [
//                       Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
//                       SizedBox(width: 8),
//                       Text('Customer Reviews & Ratings',
//                           style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
//                     ],
//                   ),
//                   Text('${controller.reviews.length} Reviews',
//                       style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
//                 ],
//               ),
//               const SizedBox(height: 14),
//
//               if (controller.reviews.isEmpty)
//                 const Center(
//                   child: Padding(
//                     padding: EdgeInsets.symmetric(vertical: 12),
//                     child: Text('No verified customer feedback submitted yet',
//                         style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
//                   ),
//                 )
//               else
//                 ListView.builder(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   itemCount: controller.reviews.length,
//                   itemBuilder: (context, idx) {
//                     final r = controller.reviews[idx];
//                     return Container(
//                       margin: const EdgeInsets.only(bottom: 10),
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF0F172A),
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: AppColors.cardBorder),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text(r.customerName ?? 'verified_customer'.tr,
//                                   style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
//                               Row(
//                                 children: List.generate(
//                                   5,
//                                   (i) => Icon(
//                                     i < r.rating ? Icons.star_rounded : Icons.star_border_rounded,
//                                     size: 13,
//                                     color: const Color(0xFFF59E0B),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           if (r.comment != null && r.comment!.isNotEmpty) ...[
//                             const SizedBox(height: 4),
//                             Text(r.comment!,
//                                 style: const TextStyle(color: Colors.white70, fontSize: 10.5, height: 1.3)),
//                           ],
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ==========================================================
//   // REUSABLE ROW & STAT HELPERS
//   // ==========================================================
//   Widget _buildTwoColInfo(
//     String label1,
//     String val1,
//     String label2,
//     String val2, {
//     bool isPhone = false,
//     bool isEmail = false,
//   }) {
//     return Row(
//       children: [
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(label1, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
//               const SizedBox(height: 2),
//               isPhone
//                   ? GestureDetector(
//                       onTap: () => launchUrl(Uri.parse('tel:$val1')),
//                       child: Text(val1,
//                           style: const TextStyle(
//                               color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
//                     )
//                   : Text(val1,
//                       style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
//             ],
//           ),
//         ),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(label2, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
//               const SizedBox(height: 2),
//               isEmail
//                   ? GestureDetector(
//                       onTap: () => launchUrl(Uri.parse('mailto:$val2')),
//                       child: Text(val2,
//                           style: const TextStyle(
//                               color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
//                     )
//                   : Text(val2,
//                       style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildBreakdownRow(String label, String value,
//       {bool isBold = false, bool isNegative = false, Color? highlightColor}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             color: isBold ? Colors.white : AppColors.textSecondary,
//             fontSize: isBold ? 11.5 : 10.5,
//             fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             color: highlightColor ?? (isNegative ? const Color(0xFF34D399) : Colors.white),
//             fontSize: isBold ? 13 : 11,
//             fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
//             fontFamily: 'monospace',
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildMetricStat(String label, String value) {
//     return Column(
//       children: [
//         Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
//         const SizedBox(height: 2),
//         Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/campaign_details_controller.dart';
import '../../create_campaign/widgets/campaign_geofence_widget.dart';
import '../../../../../data/constants/api_constants.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../widgets/custom_button.dart';
import '../../../../../theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';

class CampaignDetailsView extends GetView<CampaignDetailsController> {
  const CampaignDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const CustomBackButton(),
                  Expanded(
                    child: Center(
                      child: Text('campaign_details_title'.tr,
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
                    onPressed: () => controller.refreshCampaignDetails(),
                    tooltip: 'refresh'.tr,
                  ),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6)));
                }

                if (controller.isNotFound.value || (controller.campaign.value.id.isEmpty && !controller.isLoading.value)) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 64, color: AppColors.textMuted),
                          const SizedBox(height: 16),
                          Text(
                            'campaign_not_found'.tr,
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text('campaign_not_found_desc'.tr,
                            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => Get.back(),
                            icon: const Icon(Icons.arrow_back),
                            label: Text(
                              'back_to_campaigns'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B5CF6),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final c = controller.campaign.value;

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Meta Card
                      _buildHeaderBanner(c),
                      const SizedBox(height: 16),

                      // Dynamic Status Banner (Approval Pending OR Live Broadcast - Matching Admin Panel)
                      if (c.isApproved && !c.isPaid) ...[
                        _buildApprovalPaymentBanner(c),
                        const SizedBox(height: 16),
                      ] else if (c.isLive) ...[
                        _buildLiveBroadcastBanner(c),
                        const SizedBox(height: 16),
                      ],

                      // Quick Action Buttons (Matching Admin Panel - no View Analytics)
                      _buildQuickActionButtons(c),
                      const SizedBox(height: 18),

                      // 5 Section Navigation Tabs (All Details + 4 consolidated sections)
                      _buildSectionTabs(c),
                      const SizedBox(height: 16),

                      // Dynamic Tab Body
                      Obx(() {
                        final activeTab = controller.activeSectionTab.value;
                        if (activeTab == 'all') {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildOverviewSection(c),
                              const SizedBox(height: 18),
                              _buildMediaFleetSection(c),
                              const SizedBox(height: 18),
                              _buildScheduleBudgetSection(c),
                              const SizedBox(height: 18),
                              _buildPaymentQrSection(c),
                            ],
                          );
                        }

                        Widget body;
                        switch (activeTab) {
                          case 'media_fleet':
                            body = _buildMediaFleetSection(c);
                            break;
                          case 'schedule_budget':
                            body = _buildScheduleBudgetSection(c);
                            break;
                          case 'payment_qr':
                            body = _buildPaymentQrSection(c);
                            break;
                          case 'overview':
                          default:
                            body = _buildOverviewSection(c);
                            break;
                        }

                        final prevKey = controller.prevTabKey;
                        final nextKey = controller.nextTabKey;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            body,
                            const SizedBox(height: 18),
                            const Divider(color: AppColors.cardBorder),
                            const SizedBox(height: 12),
                            _buildTabFooterNavigation(prevKey, nextKey),
                          ],
                        );
                      }),

                      const SizedBox(height: 32),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // HEADER BANNER & ACTION ROW
  // ==========================================================
  Widget _buildHeaderBanner(CampaignModel c) {
    final statusColor = c.statusColor;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 3.5,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Text(
                          c.displayCode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          c.statusLabel.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  c.displayTitle,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      c.brandName?.isNotEmpty == true ? c.brandName! : c.displayClient,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    if (c.clientName != null && c.clientName!.isNotEmpty) ...[
                      const Text('·', style: TextStyle(color: AppColors.textMuted)),
                      Text(
                        '${'client_prefix'.tr} ${c.clientName}${c.clientCompany?.isNotEmpty == true ? ' (${c.clientCompany})' : ''}',
                        style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveBroadcastBanner(CampaignModel c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'broadcasting_live_banner_title'.tr,
                  style: const TextStyle(color: Color(0xFF34D399), fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${'operating_slot_label'.tr} ${c.dailySlotStartStr} – ${c.dailySlotEndStr} · ${c.isGeofence ? (c.deliverySummary?.insideVehicles ?? 0) : c.screensCount} ${c.isGeofence ? 'vehicles_label'.tr : 'active_screens_label'.tr}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ElevatedButton.icon(
              onPressed: controller.pauseCampaign,
              icon: const Icon(Icons.pause_rounded, color: Colors.white, size: 15),
              label: Text('pause_ad'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // DYNAMIC STATUS & APPROVAL COMPLIANCE BANNER
  // ==========================================================
  Widget _buildApprovalPaymentBanner(CampaignModel c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'campaign_approved_compliance'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'awaiting_customer_payment_desc'.tr,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: controller.goToRecordOfflinePayment,
                    icon: const Icon(Icons.payments_rounded, color: Colors.white, size: 15),
                    label: Text(
                      'record_offline_payment_title'.tr,
                      maxLines: 1,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: OutlinedButton.icon(
                    onPressed: controller.showSharePaymentModal,
                    icon: const Icon(Icons.share_outlined, color: Colors.white70, size: 14),
                    label: Text('share_link_action'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButtons(CampaignModel c) {
    final isRunning = c.isLive;
    final isPaused = c.isPaused;
    final isApprovedPendingPayment = c.isApproved && !c.isPaid;
    final isEditable = ['draft', 'pending_approval', 'rejected', 'pending'].contains(c.status.toLowerCase());

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (c.canSubmit)
          CustomButton(
            width: 165,
            height: 38,
            text: 'submit_for_review_btn'.tr,
            isGradient: true,
            onTap: controller.submitCampaign,
            prefixIcon: const Icon(Icons.send_rounded, color: Colors.white, size: 15),
          ),
        if (isRunning)
          SizedBox(
            height: 38,
            child: ElevatedButton.icon(
              onPressed: controller.pauseCampaign,
              icon: const Icon(Icons.pause_rounded, color: Colors.white, size: 16),
              label: Text('pause_ad'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        if (isPaused)
          SizedBox(
            height: 38,
            child: ElevatedButton.icon(
              onPressed: controller.startCampaign,
              icon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
              label: Text('resume_automatic_schedule'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        if (c.isPaid && !isRunning && !isPaused)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.schedule_rounded, color: Color(0xFF34D399), size: 14),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${'automatic_schedule_prefix'.tr} ${AdvertiserL10n.scheduleStatus(c.scheduleStatus)}${c.nextRunAt != null ? ' · ${'next_run_prefix'.tr} ${controller.formatDisplayDateTime(c.nextRunAt)}' : ''}',
                    style: const TextStyle(color: Color(0xFF34D399), fontSize: 10.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        if (isApprovedPendingPayment)
          CustomButton(
            width: 135,
            height: 38,
            text: 'share_link_action'.tr,
            isGradient: true,
            onTap: controller.showSharePaymentModal,
            prefixIcon: const Icon(Icons.share_outlined, color: Colors.white, size: 15),
          ),
        if (isRunning || isPaused)
          SizedBox(
            height: 38,
            child: ElevatedButton.icon(
              onPressed: controller.confirmEndCampaign,
              icon: const Icon(Icons.stop_rounded, color: Colors.white, size: 16),
              label: Text('end_ad_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        if (isEditable)
          SizedBox(
            height: 38,
            child: OutlinedButton.icon(
              onPressed: controller.goToEdit,
              icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 15),
              label: Text('edit'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.cardBorder),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        if (c.canDelete)
          SizedBox(
            height: 38,
            child: OutlinedButton.icon(
              onPressed: controller.confirmDeleteCampaign,
              icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 15),
              label: Text('delete'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 11, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFEF4444)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
      ],
    );
  }

  // ==========================================================
  // 5 SECTION NAVIGATION TABS (All Details + 4 Core Sections)
  // ==========================================================
  String _tabTitle(String key) {
    switch (key) {
      case 'all':
        return 'tab_all_details'.tr;
      case 'overview':
        return 'tab_overview_client'.tr;
      case 'media_fleet':
        return 'tab_creatives_fleet'.tr;
      case 'schedule_budget':
        return 'tab_schedule_budget'.tr;
      case 'payment_qr':
        return 'tab_payment_qr'.tr;
      default:
        return key;
    }
  }

  Widget _buildSectionTabs(CampaignModel c) {
    final tabs = [
      {'key': 'all', 'label': 'tab_all_details'.tr, 'badge': null},
      {
        'key': 'overview',
        'label': 'tab_overview_client'.tr,
        'badge': (c.clientName?.isNotEmpty == true) ? 'badge_client'.tr : null,
      },
      {
        'key': 'media_fleet',
        'label': 'tab_creatives_fleet'.tr,
        'badge': c.screensCount > 0 ? '${c.screensCount} ${'displays_label'.tr}' : null,
      },
      {
        'key': 'schedule_budget',
        'label': 'tab_schedule_budget'.tr,
        'badge': controller.formatInr(c.effectiveTotalBudget),
      },
      {
        'key': 'payment_qr',
        'label': 'tab_payment_qr'.tr,
        'badge': c.isPaid ? 'paid_status_label'.tr : 'checkout_badge'.tr,
      },
    ];

    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        itemBuilder: (context, idx) {
          final t = tabs[idx];
          final key = t['key'] as String;
          final label = t['label'] as String;
          final badge = t['badge'];

          return Obx(() {
            final isSelected = controller.activeSectionTab.value == key;

            return GestureDetector(
              onTap: () => controller.setSectionTab(key),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.primaryGradient : null,
                  color: isSelected ? null : AppColors.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : AppColors.cardBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white.withValues(alpha: 0.22) : const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textMuted,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildTabFooterNavigation(String? prevKey, String? nextKey) {
    return Column(
      children: [
        Row(
          children: [
            if (prevKey != null)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => controller.setSectionTab(prevKey),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.cardBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  ),
                  child: Text(
                    '← ${_tabTitle(prevKey)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            if (prevKey != null && nextKey != null) const SizedBox(width: 8),
            if (nextKey != null)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ElevatedButton(
                    onPressed: () => controller.setSectionTab(nextKey),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                    ),
                    child: Text(
                      '${_tabTitle(nextKey)} →',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => controller.setSectionTab('all'),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.cardBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            child: Text(
              'view_all_details_btn'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
  // ==========================================================
  // TAB 1: OVERVIEW & CLIENT DETAILS
  // ==========================================================
  Widget _buildOverviewSection(CampaignModel c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
       /* if (c.advertisementConfigurations.isNotEmpty) ...[
          _buildIndependentAdsSection(c),
          const SizedBox(height: 16),
        ],*/
        // 1A. Campaign Information
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, color: Color(0xFF8B5CF6), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('campaign_info_title'.tr,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Text(
                      'step_1_info_badge'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 9.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildTwoColInfo('campaign_name_text'.tr, c.displayTitle, 'brand_company_label'.tr, c.brandName ?? 'commercial_brand_fallback'.tr),
              const SizedBox(height: 10),
              _buildTwoColInfo(
                'campaign_type_label'.tr,
                AdvertiserL10n.campaignType(c.campaignType ?? c.type),
                'filter_category'.tr,
                AdvertiserL10n.category(c.category),
              ),
              const SizedBox(height: 10),
              _buildTwoColInfo(
                'objective_text'.tr,
                AdvertiserL10n.objective(
                  (c.objective != null && c.objective!.isNotEmpty)
                      ? c.objective
                      : c.targetAudience,
                ),
                'submitted_on_label'.tr,
                controller.formatDisplayDateTime(c.createdAt),
              ),
              const SizedBox(height: 10),
              _buildTwoColInfo(
                'submitted_by_label'.tr,
                c.submittedBy?.isNotEmpty == true ? c.submittedBy! : 'operations_staff_fallback'.tr,
                'created_at_label'.tr,
                controller.formatDisplayDate(c.createdAt),
              ),
              const SizedBox(height: 10),
              _buildTwoColInfo(
                'screen_booking_mode'.tr,
                c.slotType == 'exclusive'
                    ? 'exclusive_screen_position'.tr
                    : 'shared_rotation'.tr,
                'geo_zones_label'.tr,
                'zones_count_val'.trParams({'count': '${c.geofences.length}'}),
              ),
              if (c.description != null && c.description!.trim().isNotEmpty) ...[
                const SizedBox(height: 14),
                Text('brief_description_label'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Text(
                    c.description!,
                    style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.4),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 1B. Customer / Client Information Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B).withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.person_outline_rounded, color: Color(0xFF60A5FA), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'customer_client_details_title'.tr,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      'payment_link_recipient_badge'.tr,
                      style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildTwoColInfo('contact_person_label'.tr, c.clientName?.isNotEmpty == true ? c.clientName! : '—', 'company_name_label'.tr, c.clientCompany?.isNotEmpty == true ? c.clientCompany! : '—'),
              const SizedBox(height: 10),
              _buildTwoColInfo(
                'mobile_phone_sms_label'.tr,
                c.clientPhone?.isNotEmpty == true ? c.clientPhone! : '—',
                'email_address_invoice_label'.tr,
                c.clientEmail?.isNotEmpty == true ? c.clientEmail! : '—',
                isPhone: c.clientPhone != null && c.clientPhone!.isNotEmpty,
                isEmail: c.clientEmail != null && c.clientEmail!.isNotEmpty,
              ),
              const SizedBox(height: 10),
              _buildTwoColInfo(
                'city_state_label'.tr,
                [c.clientCity, c.clientState].whereType<String>().where((s) => s.isNotEmpty).join(', ').isEmpty
                    ? '—'
                    : [c.clientCity, c.clientState].whereType<String>().where((s) => s.isNotEmpty).join(', '),
                'pincode_label'.tr,
                c.clientPincode?.isNotEmpty == true ? c.clientPincode! : '—',
              ),
              const SizedBox(height: 10),
              Text('billing_address'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
              const SizedBox(height: 3),
              Text(
                c.clientAddress?.isNotEmpty == true ? c.clientAddress! : '—',
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
              ),
              if (c.clientLatitude != null && c.clientLongitude != null) ...[
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => controller.openExternalUrl(
                    'https://www.google.com/maps/search/?api=1&query=${c.clientLatitude},${c.clientLongitude}',
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_outlined, color: Color(0xFF60A5FA), size: 13),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${'view_map_pin_label'.tr} (${c.clientLatitude!.toStringAsFixed(4)}, ${c.clientLongitude!.toStringAsFixed(4)})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF60A5FA),
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // TAB 2: CREATIVES & FLEET TARGETING
  // ==========================================================
  Widget _buildMediaFleetSection(CampaignModel c) {
    final hasAdConfigs = c.advertisementConfigurations.isNotEmpty;
    final mqtt = controller.mqttStatus;
    final isMqttConnected = mqtt['mqttConnected'] == true || mqtt['brokerConnected'] == true;
    final onlineEdge = int.tryParse((mqtt['onlineEdgeDevices'] ?? mqtt['onlineDevices'] ?? 0).toString()) ?? 0;
    final totalEdge = int.tryParse((mqtt['totalEdgeDevices'] ?? mqtt['totalDevices'] ?? 0).toString()) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasAdConfigs) ...[
          _buildIndependentAdsSection(c),
          const SizedBox(height: 16),
        ],
        if (controller.unlinkedMediaItems.isNotEmpty || !hasAdConfigs) ...[
          _buildUnlinkedCreativeAssetsCard(controller.unlinkedMediaItems),
          const SizedBox(height: 16),
        ],

        // 2B. Geofence Locations OR Targeted Transit Inventory
        if (c.isGeofence) ...[
          if (!hasAdConfigs)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CampaignGeofenceWidget(
                    values: c.geofences,
                    readOnly: true,
                    campaignId: c.id,
                  ),
                  if (c.deliverySummary != null) ...[
                    const SizedBox(height: 10),
                    CampaignGeofenceSummaryWidget(
                      deliveryMode: 'geofence',
                      geofences: c.geofences,
                      deliverySummary: c.deliverySummary,
                    ),
                  ],
                ],
              ),
            ),
        ] else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.directions_bus_outlined, color: Color(0xFF10B981), size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'targeted_fleet_screens_title'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.35)),
                      ),
                      child: Text(
                        '${c.vehiclesCount} ${'buses_label'.tr} · ${c.screensCount} ${'screens_label'.tr}',
                        style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 9.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 4 Fleet Metrics Grid (Matching Admin Panel)
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 2.05,
                  children: [
                    _buildFleetMetricTile('${c.targets.length} ${'corridors_suffix'.tr}', 'selected_routes_label'.tr, Colors.white),
                    _buildFleetMetricTile('${c.vehiclesCount} ${'buses_label'.tr}', 'transit_fleet_label'.tr, const Color(0xFF60A5FA)),
                    _buildFleetMetricTile('${c.screensCount} ${'displays_label'.tr}', 'dooh_screens_label'.tr, const Color(0xFFC4B5FD)),
                    _buildFleetMetricTile('~${controller.formatInr(c.screensCount * 1200).replaceAll('₹ ', '')}', 'daily_commuters_label'.tr, const Color(0xFF34D399)),
                  ],
                ),
                const SizedBox(height: 12),

                // Live MQTT Transit Network Status Bar
                if (mqtt.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isMqttConnected ? const Color(0xFF34D399) : const Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Text(
                          '${'transit_telemetry_net_label'.tr} ${isMqttConnected ? 'active_ready_label'.tr : 'connecting_label'.tr}',
                          style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${'connected_displays_label'.tr} $onlineEdge / $totalEdge',
                          style: const TextStyle(color: Color(0xFF34D399), fontSize: 10.5, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                if (c.targets.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'all_city_transit_routes_desc'.tr,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ),
                  )
                else
                  Column(
                    children: List.generate(c.targets.length, (idx) {
                      final target = c.targets[idx];
                      final vCount = target.vehiclesCount > 0 ? target.vehiclesCount : target.vehicleIds.length;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          iconColor: Colors.white70,
                          collapsedIconColor: AppColors.textMuted,
                          title: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  gradient: AppTheme.primaryGradient,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  target.routeCode?.isNotEmpty == true ? target.routeCode! : '${'adv_route_code_prefix'.tr}-${target.routeId ?? idx + 1}',
                                  style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 9.5, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  target.routeName ?? target.fleetName ?? '${'city_transit_route_prefix'.tr} #${idx + 1}',
                                  style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${[target.city, target.fleetName].whereType<String>().where((s) => s.isNotEmpty).join(' · ')} · $vCount ${'buses_label'.tr} · ${target.screensCount} ${'screens_label'.tr}',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          children: [
                            if (target.vehicles.isEmpty)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'vehicle_details_unavailable'.tr,
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                                ),
                              )
                            else
                              Column(
                                children: target.vehicles.map((vRaw) {
                                  final v = vRaw is Map ? Map<String, dynamic>.from(vRaw) : <String, dynamic>{};
                                  final busNo = (v['bus_number'] ?? v['busNumber'] ?? '${'bus_hash_prefix'.tr} #${v['id'] ?? ''}').toString();
                                  final edge = v['edgeDevice'] is Map ? Map<String, dynamic>.from(v['edgeDevice']) : null;
                                  final edgeOnline = edge?['status']?.toString().toLowerCase() == 'online';
                                  final vId = v['id']?.toString();
                                  final eId = v['edge_device_id']?.toString();
                                  final matchedScreens = target.screens.where((sRaw) {
                                    if (sRaw is! Map) return false;
                                    return (vId != null && sRaw['vehicle_id']?.toString() == vId) ||
                                        (eId != null && sRaw['edge_device_id']?.toString() == eId);
                                  }).toList();

                                  return Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 6),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.cardBg,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: AppColors.cardBorder),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Text(busNo, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Text(
                                                '${'edge_prefix'.tr} ${edge?['box_id'] ?? 'not_linked_label'.tr} · ${controller.getEdgeStatusLabel(edge?['status']?.toString())}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.end,
                                                style: TextStyle(
                                                  color: edgeOnline ? const Color(0xFF34D399) : AppColors.textMuted,
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        if (matchedScreens.isEmpty)
                                          Text('whole_bus_screens_note'.tr, style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 9.5))
                                        else
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 4,
                                            children: matchedScreens.map((s) {
                                              final m = Map<String, dynamic>.from(s as Map);
                                              return Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.14),
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.35)),
                                                ),
                                                child: Text(
                                                  '${m['code'] ?? ''} · ${AdvertiserL10n.screenTypeLabel(m['type']?.toString())} · ${AdvertiserL10n.activeStatus(m['status']?.toString())}',
                                                  style: const TextStyle(color: Color(0xFFC4B5FD), fontSize: 9.5, fontWeight: FontWeight.bold),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      );
                    }),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildFleetMetricTile(String value, String label, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: valueColor, fontSize: 13, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 8.5, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // TAB 3: SCHEDULE & BUDGET BREAKDOWN
  // ==========================================================
  Widget _buildScheduleBudgetSection(CampaignModel c) {
    final pb = c.paymentBreakdown;
    final baseAmount = c.effectiveBaseBudget;
    final totalAmount = c.effectiveTotalBudget;
    final rawItems = pb != null && pb['items'] is List ? (pb['items'] as List) : <dynamic>[];
    final items = rawItems.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final baseItemList = items.where((it) => it['type']?.toString() == 'base' || it['key']?.toString() == 'base_amount').toList();
    final baseItem = baseItemList.isNotEmpty ? baseItemList.first : null;
    final nonBaseItems = items.where((it) => it != baseItem && it['key']?.toString() != 'base_amount' && it['type']?.toString() != 'base').toList();
    final double startFraction = (c.startMinutes / 1440.0).clamp(0.0, 1.0);
    final double widthFraction = (c.diffMinutes / 1440.0).clamp(0.02, (1.0 - startFraction).clamp(0.02, 1.0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 3A. Broadcast Schedule & Airtime Operating Window (Legacy campaigns without advertisementConfigurations)
        if (c.advertisementConfigurations.isEmpty) ...[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, color: Color(0xFF3B82F6), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'broadcast_schedule_airtime_title'.tr,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      '${c.actualDurationDays} ${'days_suffix'.tr} (${c.formattedDailyOperatingHours} ${'hours_per_day_short'.tr})',
                      style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 9.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildTwoColInfo(
                'broadcast_start_label'.tr,
                '${controller.formatDisplayDate(c.startDate)} · ${c.dailySlotStartStr}',
                'broadcast_end_label'.tr,
                '${controller.formatDisplayDate(c.endDate)} · ${c.dailySlotEndStr}',
              ),
              const SizedBox(height: 10),
              _buildTwoColInfo(
                'repeat_active_days_label'.tr,
                '${controller.getRepeatLabel(c.effectiveRepeatLabel)} (${c.effectiveActiveDays.map(controller.getDayLabel).join(', ')})',
                'daily_slot_hours_label'.tr,
                '${c.dailySlotStartStr} – ${c.dailySlotEndStr} (${c.formattedDailyOperatingHours} ${'hours_per_day_short'.tr})',
              ),
              const SizedBox(height: 14),

              // Dynamic Visual 24-Hour Airtime Bar (exact startMinutes / diffMinutes)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('00:00 (${'time_night_label'.tr})', style: const TextStyle(color: AppColors.textMuted, fontSize: 9)),
                        Flexible(
                          child: Text(
                            '${'active_slot_prefix'.tr} ${c.dailySlotStartStr} ${'to_word'.tr} ${c.dailySlotEndStr} (${c.formattedDailyOperatingHours} ${'hours_per_day_short'.tr})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 9.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text('24:00 (${'time_midnight_label'.tr})', style: const TextStyle(color: AppColors.textMuted, fontSize: 9)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 10,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: LayoutBuilder(
                        builder: (ctx, constraints) {
                          final totalW = constraints.maxWidth;
                          return Stack(
                            children: [
                              Positioned(
                                left: totalW * startFraction,
                                width: (totalW * widthFraction).clamp(6.0, totalW),
                                top: 0,
                                bottom: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Timezone & Total Airtime Footer
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.public_rounded, size: 13, color: AppColors.textMuted),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${'timezone_label'.tr} ${c.timezone ?? 'gmt_05_30_india_standard_time'.tr}',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${'total_airtime_label'.tr}: ~${c.formattedTotalAirtimeHours} ${'hours_label'.tr} (${c.activeBroadcastDaysCount} ${'active_days_label'.tr})',
                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ],

        // 3B. Budget & Itemized Tax Invoice Breakdown (Real paymentBreakdown from API - no fake GST)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.receipt_long_outlined, color: Color(0xFF10B981), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'budget_invoice_breakdown_title'.tr,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      '${'total_payable_colon'.tr} ${controller.formatInr(totalAmount)}',
                      style: const TextStyle(color: Color(0xFF34D399), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Summary Cards
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.55,
                children: [
                  _buildBudgetSummaryCard(
                    title: baseItem?['label']?.toString() ?? 'campaign_base_budget_label'.tr,
                    amount: controller.formatInr(baseAmount),
                    sub: 'total_flight_investment_sub'.tr,
                  ),
                  ...nonBaseItems.map((it) {
                    final amt = double.tryParse(it['amount']?.toString() ?? '0') ?? 0.0;
                    final type = it['type']?.toString() ?? 'charge';
                    final isDiscount = type == 'discount' || amt < 0;
                    final subLabel = isDiscount
                        ? 'special_discount_sub'.tr
                        : (type == 'tax' ? 'statutory_tax_sub'.tr : 'addon_service_fee_sub'.tr);
                    return _buildBudgetSummaryCard(
                      title: it['label']?.toString() ?? 'fee_label'.tr,
                      amount: '${isDiscount ? '- ' : '+ '}${controller.formatInr(amt.abs())}',
                      sub: subLabel,
                      amountColor: isDiscount ? const Color(0xFF34D399) : Colors.white,
                    );
                  }),
                  if (nonBaseItems.isEmpty && (totalAmount - baseAmount).abs() > 0.5)
                    _buildBudgetSummaryCard(
                      title: 'taxes_surcharges_label'.tr,
                      amount: '+ ${controller.formatInr(totalAmount - baseAmount)}',
                      sub: 'addons_gst_sub'.tr,
                    ),
                  _buildBudgetSummaryCard(
                    title: 'total_payable_label'.tr,
                    amount: controller.formatInr(totalAmount),
                    sub: 'client_checkout_amount_sub'.tr,
                    amountColor: const Color(0xFF34D399),
                    isHighlight: true,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Itemized Billing Ledger Table
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'itemized_billing_ledger_label'.tr.toUpperCase(),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 10),
                    if (items.isNotEmpty)
                      ...items.map((it) {
                        final label = it['label']?.toString() ?? 'fee_label'.tr;
                        final amt = double.tryParse(it['amount']?.toString() ?? '0') ?? 0.0;
                        final type = it['type']?.toString() ?? 'charge';
                        final isBase = type == 'base' || it['key']?.toString() == 'base_amount';
                        final isDiscount = type == 'discount' || amt < 0;
                        final prefix = isBase ? '' : (isDiscount ? '- ' : '+ ');
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: _buildBreakdownRow(
                            label,
                            '$prefix${controller.formatInr(amt.abs())}',
                            isNegative: isDiscount,
                          ),
                        );
                      })
                    else
                      Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: _buildBreakdownRow('campaign_base_budget_label'.tr, controller.formatInr(baseAmount)),
                      ),
                    const Divider(color: AppColors.cardBorder, height: 18),
                    _buildBreakdownRow(
                      'grand_total_checkout_label'.tr,
                      controller.formatInr(totalAmount),
                      isBold: true,
                      highlightColor: const Color(0xFF34D399),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetSummaryCard({
    required String title,
    required String amount,
    required String sub,
    Color amountColor = Colors.white,
    bool isHighlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isHighlight ? const Color(0xFF10B981).withValues(alpha: 0.10) : const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isHighlight ? const Color(0xFF10B981).withValues(alpha: 0.45) : AppColors.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isHighlight ? const Color(0xFF34D399) : AppColors.textMuted,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: amountColor, fontSize: 13.5, fontWeight: FontWeight.w900, fontFamily: 'monospace'),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 9),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // TAB 4: PAYMENT & QR ATTRIBUTION & LIFECYCLE
  // ==========================================================
  Widget _buildPaymentQrSection(CampaignModel c) {
    final bool isApproved = controller.isPaymentApproved;
    final bool isPaid = c.isPaid;
    final double totalAmount = c.effectiveTotalBudget;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4A. Customer Payment Checkout & Link Dispatch
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.share_rounded, color: Colors.white, size: 15),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'payment_checkout_dispatch_title'.tr,
                          style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'payment_checkout_dispatch_sub'.tr,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (isPaid ? const Color(0xFF10B981) : !isApproved ? const Color(0xFFF59E0B) : const Color(0xFFF59E0B))
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: (isPaid ? const Color(0xFF10B981) : const Color(0xFFF59E0B)).withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  isPaid
                      ? 'payment_settled_badge'.tr
                      : !isApproved
                          ? 'approval_pending_locked_badge'.tr
                          : '${'awaiting_payment_badge_prefix'.tr} ${controller.formatInr(totalAmount)}',
                  style: TextStyle(
                    color: isPaid ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              if (isPaid) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF34D399), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${'payment_of_prefix'.tr} ${controller.formatInr(totalAmount)} ${'payment_cleared_ready_suffix'.tr}',
                              style: const TextStyle(color: Color(0xFF34D399), fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      if (!c.isLive && !c.isPaused) ...[
                        const SizedBox(height: 10),
                        CustomButton(
                          width: 155,
                          height: 36,
                          text: 'launch_live_btn'.tr,
                          isGradient: true,
                          onTap: controller.startCampaign,
                          prefixIcon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 15),
                        ),
                      ],
                    ],
                  ),
                ),
                if (c.payment != null &&
                    (c.payment!['payment_mode'] == 'offline' || c.payment!['offline_method'] != null)) ...[
                  const SizedBox(height: 12),
                  _buildOfflineSettlementCard(c),
                ],
              ] else if (!isApproved) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded, color: Color(0xFFFBBF24), size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'approval_required_heading'.tr.toUpperCase(),
                              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${'campaign_currently_prefix'.tr} ${c.statusLabel}. ${'payment_locked_until_approved'.tr}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Approved & Unpaid: Public Checkout URL + Inline SMS / Email / WhatsApp + Offline Mode
                Text(
                  'public_checkout_url_label'.tr,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          controller.checkoutPaymentUrl,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF60A5FA), fontFamily: 'monospace', fontSize: 10.5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => controller.copyToClipboard(
                          controller.checkoutPaymentUrl,
                          'checkout_link_copied_msg'.tr,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.copy_rounded, color: Colors.white, size: 13),
                              const SizedBox(width: 4),
                              Text('copy_link_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Inline SMS Dispatch
                Text('send_sms_checkout_link'.tr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: TextField(
                          controller: controller.smsPhoneController,
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'enter_client_mobile_hint'.tr,
                            hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Obx(() => SizedBox(
                          height: 42,
                          child: ElevatedButton.icon(
                            onPressed: controller.isSharingPayment.value
                                ? null
                                : () => controller.sharePaymentLink(
                                      channel: 'sms',
                                      recipient: controller.smsPhoneController.text,
                                    ),
                            icon: const Icon(Icons.sms_outlined, color: Colors.white, size: 14),
                            label: Text('send_sms'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF10B981),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        )),
                  ],
                ),
                const SizedBox(height: 12),

                // Inline Email Dispatch
                Text('send_email_invoice_checkout'.tr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: TextField(
                          controller: controller.emailInvoiceController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'enter_client_email_hint'.tr,
                            hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Obx(() => SizedBox(
                          height: 42,
                          child: ElevatedButton.icon(
                            onPressed: controller.isSharingPayment.value
                                ? null
                                : () => controller.sharePaymentLink(
                                      channel: 'email',
                                      recipient: controller.emailInvoiceController.text,
                                    ),
                            icon: const Icon(Icons.mail_outline_rounded, color: Colors.white, size: 14),
                            label: Text('send_email'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        )),
                  ],
                ),
                const SizedBox(height: 12),

                // WhatsApp Share CTA
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: controller.shareViaWhatsApp,
                    icon: const Icon(Icons.chat_rounded, color: Colors.white, size: 16),
                    label: Text('share_via_whatsapp_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Offline Payment Recording Section
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.38)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'received_offline_prompt'.tr,
                              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
                            ),
                            child: Text(
                              'offline_mode_badge'.tr,
                              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'record_offline_desc'.tr,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        width: double.infinity,
                        height: 40,
                        text: 'record_offline_payment_title'.tr,
                        isGradient: true,
                        onTap: controller.goToRecordOfflinePayment,
                        prefixIcon: const Icon(Icons.payments_rounded, color: Colors.white, size: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4B. Dynamic QR Code Identity
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.qr_code_2_rounded, color: Color(0xFF10B981), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'dynamic_qr_lead_attribution_title'.tr,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      '● ${'live_attribution_engine_badge'.tr}',
                      style: const TextStyle(color: Color(0xFF34D399), fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 86,
                    height: 86,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=${Uri.encodeComponent(controller.qrTrackingUrl)}',
                        width: 74,
                        height: 74,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(Icons.qr_code_2_rounded, size: 54, color: Colors.black),
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF8B5CF6))));
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('qr_code_id_label'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
                        const SizedBox(height: 2),
                        Text(
                          controller.effectiveQrCode,
                          style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                        ),
                        const SizedBox(height: 6),
                        Text('gateway_redirect_link_label'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
                        const SizedBox(height: 2),
                        Text(
                          controller.qrTrackingUrl,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10, fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Obx(() => Column(
                            children: [
                              Text('total_scans_label'.tr.toUpperCase(), style: const TextStyle(color: AppColors.textMuted, fontSize: 9, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 3),
                              Text(
                                controller.formatInr(controller.qrScans.value).replaceAll('₹ ', ''),
                                style: const TextStyle(color: Color(0xFF34D399), fontSize: 15, fontWeight: FontWeight.w900),
                              ),
                            ],
                          )),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          Text('attribution_status_label'.tr.toUpperCase(), style: const TextStyle(color: AppColors.textMuted, fontSize: 9, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 3),
                          Text(
                            'gps_iot_active_label'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => controller.copyToClipboard(controller.qrTrackingUrl, 'qr_link_copied_msg'.tr),
                      icon: const Icon(Icons.share_outlined, color: Colors.white70, size: 14),
                      label: Text('share_qr_link_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.cardBorder),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () => controller.openExternalUrl(controller.qrTrackingUrl),
                        icon: const Icon(Icons.open_in_new_rounded, color: Colors.white, size: 14),
                        label: Text('open_qr_link_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4C. Campaign Lifecycle & Verification Track (6 steps matching Admin Panel)
        _buildLifecycleTrackCard(c),
        const SizedBox(height: 16),

        // 4D. Customer Reviews & Ratings
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('customer_reviews_ratings_title'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${controller.reviews.length} ${'reviews_count_suffix'.tr}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
                ],
              ),
              const SizedBox(height: 14),
              if (controller.reviews.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text('no_verified_feedback_yet'.tr,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.reviews.length,
                  itemBuilder: (context, idx) {
                    final r = controller.reviews[idx];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(r.customerName ?? 'verified_customer'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(
                                  5,
                                  (i) => Icon(
                                    i < r.rating ? Icons.star_rounded : Icons.star_border_rounded,
                                    size: 13,
                                    color: const Color(0xFFF59E0B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (r.comment != null && r.comment!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(r.comment!,
                                style: const TextStyle(color: Colors.white70, fontSize: 10.5, height: 1.3)),
                          ],
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOfflineSettlementCard(CampaignModel c) {
    final p = c.payment!;
    final proofUrl = p['proof_url']?.toString() ?? '';
    final resolvedProof = proofUrl.isNotEmpty ? ApiConstants.resolveFileUrl(proofUrl) : '';
    final isProofImage = RegExp(r'\.(png|jpe?g|webp|gif)(\?|$)', caseSensitive: false).hasMatch(proofUrl);
    final collector = p['collector'] is Map ? Map<String, dynamic>.from(p['collector']) : null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFF59E0B), shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${'settled_via_offline_prefix'.tr} ${AdvertiserL10n.offlineMethod((p['offline_method'] ?? p['payment_mode'])?.toString()).toUpperCase()}',
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${'ref_prefix'.tr} ${p['reference_number'] ?? p['cheque_number'] ?? p['utr_number'] ?? 'N/A'}',
                  style: const TextStyle(color: Color(0xFFFBBF24), fontFamily: 'monospace', fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildTwoColInfo(
            'amount_label'.tr,
            p['amount'] != null ? controller.formatInr(num.tryParse(p['amount'].toString()) ?? 0) : controller.formatInr(c.effectiveTotalBudget),
            'settled_on_label'.tr,
            controller.formatDisplayDateTime((p['paid_at'] ?? p['collected_at'])?.toString()),
          ),
          if (p['bank_name'] != null || p['cheque_date'] != null) ...[
            const SizedBox(height: 8),
            _buildTwoColInfo(
              'bank_name_label'.tr,
              (p['bank_name'] ?? '—').toString(),
              'cheque_date_label'.tr,
              controller.formatDisplayDate(p['cheque_date']?.toString()),
            ),
          ],
          if (p['transaction_id'] != null || p['verified_by_name'] != null) ...[
            const SizedBox(height: 8),
            _buildTwoColInfo(
              'transaction_id_label'.tr,
              (p['transaction_id'] ?? p['utr_number'] ?? p['reference_number'] ?? '—').toString(),
              'verified_by_label'.tr,
              (p['verified_by_name'] ?? collector?['name'] ?? '—').toString(),
            ),
          ],
          if (p['remarks'] != null && p['remarks'].toString().trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('${'remarks_label'.tr}: ${p['remarks']}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5)),
          ],
          if (resolvedProof.isNotEmpty) ...[
            const SizedBox(height: 10),
            if (isProofImage) ...[
              GestureDetector(
                onTap: () => controller.openExternalUrl(resolvedProof),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(resolvedProof, height: 140, width: double.infinity, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: () => controller.openExternalUrl(resolvedProof),
              icon: const Icon(Icons.open_in_new_rounded, size: 14, color: Color(0xFF60A5FA)),
              label: Text('open_payment_proof_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF3B82F6)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLifecycleTrackCard(CampaignModel c) {
    final bool isApprovedOrBeyond = c.isApproved || c.isLive || c.isPaused || c.isCompleted;
    final steps = [
      {
        'label': 'lifecycle_submitted_label'.tr,
        'date': controller.formatDisplayDate(c.createdAt),
        'done': true,
        'current': false,
      },
      {
        'label': 'status_under_review'.tr,
        'date': c.verifiedAt != null
            ? controller.formatDisplayDate(c.verifiedAt)
            : (c.isPending ? 'status_in_progress'.tr : (c.isDraftStatus ? 'pending'.tr : 'status_completed'.tr)),
        'done': !c.isDraftStatus,
        'current': c.isPending,
      },
      {
        'label': 'status_approved'.tr,
        'date': c.approvedAt != null
            ? controller.formatDisplayDate(c.approvedAt)
            : (isApprovedOrBeyond ? 'status_passed'.tr : 'pending'.tr),
        'done': isApprovedOrBeyond,
        'current': false,
      },
      {
        'label': 'lifecycle_payment_label'.tr,
        'date': c.isPaid ? 'status_settled'.tr : 'pending'.tr,
        'done': c.isPaid,
        'current': c.isApproved && !c.isPaid,
      },
      {
        'label': 'lifecycle_live_broadcast_label'.tr,
        'date': c.isLive
            ? 'active'.tr
            : (c.isCompleted ? 'status_finished'.tr : 'status_waiting_launch'.tr),
        'done': c.isLive || c.isCompleted,
        'current': c.isLive,
      },
      {
        'label': 'status_completed'.tr,
        'date': c.isCompleted ? 'status_finished'.tr : 'status_future'.tr,
        'done': c.isCompleted,
        'current': false,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'campaign_lifecycle_track_title'.tr.toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: List.generate(steps.length, (i) {
                final s = steps[i];
                final done = s['done'] as bool;
                final current = s['current'] as bool;
                return Row(
                  children: [
                    SizedBox(
                      width: 82,
                      child: Column(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              gradient: done ? AppTheme.primaryGradient : null,
                              color: done
                                  ? null
                                  : (current ? const Color(0xFFF59E0B) : const Color(0xFF0F172A)),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: done
                                    ? Colors.transparent
                                    : (current ? const Color(0xFFFBBF24) : AppColors.cardBorder),
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              done
                                  ? Icons.check_rounded
                                  : (current ? Icons.bolt_rounded : Icons.circle_outlined),
                              size: 14,
                              color: (done || current) ? Colors.white : AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s['label'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: current ? const Color(0xFFFBBF24) : (done ? Colors.white : AppColors.textMuted),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s['date'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                    if (i < steps.length - 1)
                      Container(
                        width: 20,
                        height: 2,
                        margin: const EdgeInsets.only(bottom: 24),
                        color: done ? const Color(0xFF10B981) : AppColors.cardBorder,
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // REUSABLE ROW & STAT HELPERS
  // ==========================================================
  Widget _buildTwoColInfo(
      String label1,
      String val1,
      String label2,
      String val2, {
        bool isPhone = false,
        bool isEmail = false,
      }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label1, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
              const SizedBox(height: 2),
              isPhone
                  ? GestureDetector(
                onTap: () => launchUrl(Uri.parse('tel:$val1')),
                child: Text(val1,
                    style: const TextStyle(
                        color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
              )
                  : Text(val1,
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label2, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
              const SizedBox(height: 2),
              isEmail
                  ? GestureDetector(
                onTap: () => launchUrl(Uri.parse('mailto:$val2')),
                child: Text(val2,
                    style: const TextStyle(
                        color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
              )
                  : Text(val2,
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBreakdownRow(String label, String value,
      {bool isBold = false, bool isNegative = false, Color? highlightColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isBold ? Colors.white : AppColors.textSecondary,
              fontSize: isBold ? 11.5 : 10.5,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: highlightColor ?? (isNegative ? const Color(0xFF34D399) : Colors.white),
              fontSize: isBold ? 13 : 11,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnlinkedCreativeAssetsCard(List<NormalizedCampaignMedia> assets) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.video_library_outlined, size: 16, color: Color(0xFF6366F1)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'creative_media_assets_title'.tr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.35)),
                ),
                child: Text(
                  '${assets.length} ${'attached_assets_suffix'.tr}',
                  style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          if (assets.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              alignment: Alignment.center,
              child: Text(
                'no_creative_assets_msg'.tr,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
              ),
            )
          else
            Column(
              children: assets.asMap().entries.map((entry) {
                final idx = entry.key;
                final asset = entry.value;
                final isVideo = asset.type == 'Video';
                final isPdf = asset.type == 'PDF';
                final isUrl = asset.type == 'URL';

                return Container(
                  margin: EdgeInsets.only(bottom: idx == assets.length - 1 ? 0 : 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${idx + 1}. ${asset.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6366F1).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.45)),
                            ),
                            child: Text(
                              AdvertiserL10n.mediaType(asset.type).toUpperCase(),
                              style: const TextStyle(color: Color(0xFFA5B4FC), fontSize: 9.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${asset.resolution} · ${asset.duration} · ${asset.size}',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                      ),
                      const SizedBox(height: 10),
                      if (!isVideo && !isPdf && !isUrl && asset.url.isNotEmpty)
                        GestureDetector(
                          onTap: () => _openFullImageDialog(asset.url),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              asset.url,
                              width: double.infinity,
                              height: 150,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => TextButton.icon(
                                onPressed: () => controller.openExternalUrl(asset.url),
                                icon: const Icon(Icons.open_in_new_rounded, size: 14),
                                label: Text('open_media_btn'.tr, style: const TextStyle(fontSize: 11)),
                              ),
                            ),
                          ),
                        )
                      else if (isVideo)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF60A5FA), size: 18),
                            label: Text('play_open_video_btn'.tr, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                            onPressed: () => controller.openExternalUrl(asset.url),
                          ),
                        )
                      else if (isPdf)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFEF4444), size: 18),
                            label: Text('open_pdf_btn'.tr, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                            onPressed: () => controller.openExternalUrl(asset.url),
                          ),
                        )
                      else
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E293B),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.link_rounded, color: Color(0xFF38BDF8), size: 18),
                            label: Text(
                              asset.youtubeId != null ? 'watch_on_youtube_btn'.tr : 'visit_link_btn'.tr,
                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () => controller.openExternalUrl(asset.url),
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildIndependentAdsSection(CampaignModel c) {
    final ads = c.advertisementConfigurations;
    if (ads.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'independent_screen_ads_title'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'independent_screen_ads_sub'.tr,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.4)),
                ),
                child: Text(
                  'ads_count_badge'.trParams({'count': ads.length.toString()}),
                  style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(ads.length, (index) {
            final ad = ads[index];
            return Obx(() {
              final isOpen = controller.expandedAdId.value == ad.id;
              final primaryMedia = ad.media.isNotEmpty ? ad.media.first : null;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isOpen ? const Color(0xFF3B82F6).withValues(alpha: 0.7) : AppColors.cardBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => controller.toggleAdExpanded(ad.id),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2563EB),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 10),
                            _buildAdCreativeThumbnail(primaryMedia),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          ad.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      if (!ad.isEnabled) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEF4444).withValues(alpha: 0.16),
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.45)),
                                          ),
                                          child: Text(
                                            'status_disabled'.tr,
                                            style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 9, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ad.screensDisplayLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ad.scheduleSummaryText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              isOpen ? Icons.remove_rounded : Icons.add_rounded,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isOpen)
                      Container(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(color: Color(0xFF1E293B), height: 16),
                            _buildAdMediaPlaylistBox(ad),
                            const SizedBox(height: 10),
                            _buildAdGeoLocationsBox(ad),
                            const SizedBox(height: 10),
                            _buildAdScheduleDeliveryBox(ad),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            });
          }),
        ],
      ),
    );
  }

  Widget _buildAdCreativeThumbnail(CampaignMediaAsset? asset) {
    if (asset == null || (asset.fileUrl ?? '').trim().isEmpty) {
      return Container(
        width: 72,
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.cardBorder),
        ),
        alignment: Alignment.center,
        child: Text('no_media_label'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold)),
      );
    }

    final rawUrl = asset.fileUrl!.trim();
    final resolvedUrl = ApiConstants.resolveFileUrl(rawUrl);
    final rawType = (asset.mediaType ?? '').toLowerCase();
    final lowerUrl = rawUrl.toLowerCase();
    final isVideo = rawType == 'video' || lowerUrl.endsWith('.mp4') || lowerUrl.endsWith('.mov') || lowerUrl.endsWith('.webm');
    final isPdf = rawType == 'pdf' || lowerUrl.endsWith('.pdf');
    final ytId = controller.extractYouTubeId(rawUrl);

    if (ytId != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          'https://img.youtube.com/vi/$ytId/hqdefault.jpg',
          width: 72,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _mediaFallbackIcon(Icons.play_circle_fill_rounded, 'gov_campaign_details.yt_badge'.tr),
        ),
      );
    }
    if (isVideo) {
      return _mediaFallbackIcon(Icons.play_circle_fill_rounded, 'adv_badge_video'.tr);
    }
    if (isPdf) {
      return _mediaFallbackIcon(Icons.picture_as_pdf_rounded, 'gov_campaign_pdf'.tr);
    }
    return GestureDetector(
      onTap: () => _openFullImageDialog(resolvedUrl),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          resolvedUrl,
          width: 72,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _mediaFallbackIcon(Icons.broken_image_outlined, 'gov_campaign_details.img_badge'.tr),
        ),
      ),
    );
  }

  Widget _mediaFallbackIcon(IconData icon, String label) {
    return Container(
      width: 72,
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFF60A5FA), size: 20),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 8.5, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAdMediaPlaylistBox(CampaignAdConfigModel ad) {
    final items = ad.media;
    return Obx(() {
      final showPlaylist = controller.expandedPlaylistAdIds.contains(ad.id);
      return Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => controller.toggleAdPlaylist(ad.id),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'media_playlist_count'.trParams({'count': items.length.toString()}),
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Icon(
                      showPlaylist ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            if (showPlaylist)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: items.isEmpty
                    ? Text('no_media_attached'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 11))
                    : Column(
                        children: items.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final asset = entry.value;
                          final rawUrl = (asset.fileUrl ?? '').trim();
                          final resolved = ApiConstants.resolveFileUrl(rawUrl);
                          final mType = (asset.mediaType ?? 'image').toLowerCase();
                          final isVideo = mType == 'video' || rawUrl.toLowerCase().endsWith('.mp4');
                          final isPdf = mType == 'pdf' || rawUrl.toLowerCase().endsWith('.pdf');
                          final dur = asset.displayDurationSec ?? asset.durationSec ?? ad.displayDurationSec;
                          return Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              children: [
                                _buildAdCreativeThumbnail(asset),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${idx + 1}. ${asset.displayName}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${AdvertiserL10n.mediaType(mType)} / ${'seconds_count'.trParams({'sec': '$dur'})}${asset.fileSize != null ? ' / ${asset.fileSize}' : ''}${asset.resolution != null ? ' / ${asset.resolution}' : ''}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ),
                                if (resolved.isNotEmpty)
                                  IconButton(
                                    icon: Icon(
                                      isVideo
                                          ? Icons.play_arrow_rounded
                                          : (isPdf ? Icons.open_in_new_rounded : Icons.fullscreen_rounded),
                                      color: const Color(0xFF60A5FA),
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      if (!isVideo && !isPdf && controller.extractYouTubeId(rawUrl) == null) {
                                        _openFullImageDialog(resolved);
                                      } else {
                                        launchUrl(Uri.parse(resolved), mode: LaunchMode.externalApplication);
                                      }
                                    },
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildAdGeoLocationsBox(CampaignAdConfigModel ad) {
    final fences = ad.geofences;
    final validFences = fences.where((f) => f.latitude != null && f.longitude != null).toList();

    return Obx(() {
      final showGeo = controller.expandedGeoAdIds.contains(ad.id);
      return Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => controller.toggleAdGeo(ad.id),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'geo_locations_count'.trParams({'count': fences.length.toString()}),
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Icon(
                      showGeo ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            if (showGeo)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (fences.isEmpty)
                      Text('no_locations_selected'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 11))
                    else
                      ...fences.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final f = entry.value;
                        final kmVal = f.radiusM / 1000.0;
                        final kmText = kmVal == kmVal.roundToDouble() ? kmVal.toStringAsFixed(0) : kmVal.toStringAsFixed(1);
                        final title = f.label.trim().isNotEmpty ? f.label.trim() : 'location_n'.trParams({'n': '${idx + 1}'});
                        return Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(top: idx == 0 ? 4 : 6),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                              ),
                              if (f.address.trim().isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  f.address.trim(),
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                'geo_coords_summary'.trParams({
                                  'radius': kmText,
                                  'lat': f.latitude != null ? f.latitude!.toString() : '-',
                                  'lng': f.longitude != null ? f.longitude!.toString() : '-',
                                }),
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                              ),
                            ],
                          ),
                        );
                      }),
                    if (validFences.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        height: 165,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(validFences.first.latitude!, validFences.first.longitude!),
                            initialZoom: validFences.length == 1 ? 12.0 : 10.0,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.vmovexa.app',
                            ),
                            CircleLayer(
                              circles: [
                                for (final f in validFences)
                                  CircleMarker(
                                    point: LatLng(f.latitude!, f.longitude!),
                                    radius: f.radiusM.toDouble(),
                                    useRadiusInMeter: true,
                                    color: const Color(0xFF2563EB).withValues(alpha: 0.16),
                                    borderColor: const Color(0xFF2563EB),
                                    borderStrokeWidth: 2.0,
                                  ),
                              ],
                            ),
                            MarkerLayer(
                              markers: [
                                for (final f in validFences)
                                  Marker(
                                    point: LatLng(f.latitude!, f.longitude!),
                                    width: 20,
                                    height: 20,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2563EB),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4)],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildAdScheduleDeliveryBox(CampaignAdConfigModel ad) {
    final screenNames = ad.screensNamesLabel;
    final scheduleLabel = ad.scheduleType == 'shift' ? ad.shiftDisplayLabel : 'exact_slot_label'.tr;
    final runningTime = '${ad.startTime} - ${ad.endTime}${ad.endsNextDay ? ' (${'plus_one_day_suffix'.tr})' : ''}';
    final dates = '${ad.startDate.isNotEmpty ? controller.formatDisplayDate(ad.startDate) : '-'} - ${ad.endDate.isNotEmpty ? controller.formatDisplayDate(ad.endDate) : '-'}';
    final activeDays = ad.activeDays.isNotEmpty ? ad.activeDays.map(controller.getDayLabel).join(', ') : '-';
    final durationText = 'seconds_count'.trParams({'sec': ad.displayDurationSec.toString()});
    final fallbackText = ad.fallbackBehavior == 'default' ? 'fallback_default_content'.tr : 'fallback_pause_ad'.tr;
    final priorityLower = ad.priority.trim().toLowerCase();
    final priorityText = priorityLower == 'low'
        ? 'priority_low_short'.tr
        : (priorityLower == 'high' ? 'priority_high_short'.tr : 'priority_normal_short'.tr);

    final rows = <MapEntry<String, String>>[
      MapEntry('screen_label'.tr, screenNames),
      MapEntry('schedule_label'.tr, scheduleLabel),
      MapEntry('running_time_label'.tr, runningTime),
      MapEntry('dates_label'.tr, dates),
      MapEntry('active_days_label'.tr, activeDays),
      MapEntry('display_duration_label'.tr, durationText),
      MapEntry('priority_label'.tr, priorityText),
      MapEntry('rotation_weight_label'.tr, '${ad.rotationWeight}'),
      MapEntry('outside_zone_gps_label'.tr, fallbackText),
    ];

    return Obx(() {
      final showSchedule = controller.expandedScheduleAdIds.contains(ad.id);
      return Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => controller.toggleAdSchedule(ad.id),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'schedule_and_delivery'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Icon(
                      showSchedule ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            if (showSchedule)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
                child: Column(
                  children: [
                    for (int i = 0; i < rows.length; i += 2) ...[
                      if (i > 0) const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildScheduleFieldItem(rows[i].key, rows[i].value)),
                          const SizedBox(width: 10),
                          if (i + 1 < rows.length)
                            Expanded(child: _buildScheduleFieldItem(rows[i + 1].key, rows[i + 1].value))
                          else
                            const Expanded(child: SizedBox.shrink()),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildScheduleFieldItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _openFullImageDialog(String url) {
    if (url.isEmpty) return;
    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 42),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Get.back(),
              child: Text('close'.tr, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
