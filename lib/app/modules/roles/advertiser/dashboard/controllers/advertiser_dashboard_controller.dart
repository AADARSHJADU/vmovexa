// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:vmovexa/app/data/models/campaign_model.dart';
// import 'package:vmovexa/app/data/services/advertiser_service.dart';
// import 'package:vmovexa/app/data/services/storage_service.dart';
// import '../../../../../routes/app_routes.dart';
//
// class AdvertiserDashboardController extends GetxController {
//   final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
//
//   final RxInt selectedNavIndex = 0.obs;
//   final RxString tab4Mode = 'profile'.obs; // 'profile', 'billing', 'help'
//   final RxString selectedReportCampaign = 'Summer Sale 2026'.obs;
//   final RxString selectedReportRange = '20 May 2026 - 10 Jun 2026'.obs;
//   final List<String> reportCampaigns = ['Summer Sale 2026', 'Monsoon Offer', 'New Product Launch'];
//   final List<String> reportRanges = ['20 May 2026 - 10 Jun 2026', '15 May 2026 - 30 May 2026'];
//
//   void switchToBillingPayment() {
//     Get.toNamed(Routes.ADVERTISER_BILLING);
//   }
//
//   // Loading & Refreshing States
//   final RxBool isLoading = false.obs;
//   final RxBool isRefreshing = false.obs;
//   final RxBool isAnalyticsLoading = false.obs;
//   final RxBool isBillingLoading = false.obs;
//
//   // Real data state
//   final RxList<CampaignModel> allCampaigns = <CampaignModel>[].obs;
//   final RxList<CampaignModel> filteredCampaigns = <CampaignModel>[].obs;
//   final RxMap<String, dynamic> overviewStats = <String, dynamic>{}.obs;
//   final RxMap<String, dynamic> mqttStatus = <String, dynamic>{}.obs;
//   final RxList<Map<String, dynamic>> perfSeries = <Map<String, dynamic>>[].obs;
//   final RxMap<String, dynamic> walletData = <String, dynamic>{}.obs;
//   final RxList<dynamic> invoicesList = <dynamic>[].obs;
//   final RxList<dynamic> transactionsList = <dynamic>[].obs;
//
//   // Active status category filter pill selection inside Campaigns Tab
//   final RxString activeFilter = 'All'.obs;
//   final RxString searchQuery = ''.obs;
//   final RxString selectedSort = 'Recent'.obs;
//   final List<String> statusTabs = [
//     'All',
//     'Under Review',
//     'Approved',
//     'Running',
//     'Scheduled',
//     'Draft',
//     'Completed',
//     'Paused',
//   ];
//   final List<String> sortOptions = ['Recent', 'Name', 'Budget-High', 'Budget-Low', 'Screens'];
//
//   // Lifecycle & Flow (Tab 2) state
//   final RxString activeLifecycleTab = 'pipeline'.obs; // 'pipeline' | 'roles' | 'matrix'
//   final RxInt selectedPipelineStep = 1.obs;
//   final RxBool showDiagram = true.obs;
//   final RxString activeLifecycleStage = 'all'.obs;
//   final RxString busyCampaignId = ''.obs;
//
//   AdvertiserService get _service => AdvertiserService.to;
//
//   @override
//   void onInit() {
//     super.onInit();
//     ever(activeFilter, (_) => _applyFilter());
//     ever(searchQuery, (_) => _applyFilter());
//     ever(selectedSort, (_) => _applyFilter());
//     loadDashboardData();
//   }
//
//   void openDrawer() {
//     scaffoldKey.currentState?.openDrawer();
//   }
//
//   /// Initial load or pull-to-refresh
//   Future<void> loadDashboardData({bool isRefresh = false}) async {
//     if (isRefresh) {
//       isRefreshing.value = true;
//     } else {
//       isLoading.value = true;
//     }
//     try {
//       await Future.wait([
//         fetchCampaigns(),
//         fetchOverviewAnalytics(),
//         fetchMqttStatus(),
//         fetchBillingData(),
//       ]);
//     } catch (e) {
//       debugPrint('Error loading advertiser dashboard data: $e');
//     } finally {
//       isLoading.value = false;
//       isRefreshing.value = false;
//     }
//   }
//
//   /// GET /api/v1/campaigns
//   Future<void> fetchCampaigns() async {
//     try {
//       final res = await _service.getCampaigns(ownerType: 'advertiser');
//       if (res.success && res.data != null) {
//         allCampaigns.assignAll(res.data!);
//         _applyFilter();
//         debugPrint('✅ [Campaigns] loaded ${allCampaigns.length} campaigns');
//       } else {
//         debugPrint('⚠️ [Campaigns] fetchCampaigns returned: ${res.message}');
//       }
//     } catch (e, stack) {
//       debugPrint('❌ Error fetching campaigns: $e\n$stack');
//     }
//   }
//
//   /// GET /api/v1/campaigns/analytics/overview
//   Future<void> fetchOverviewAnalytics() async {
//     isAnalyticsLoading.value = true;
//     try {
//       final res = await _service.getOverviewAnalytics();
//       if (res.success && res.data != null) {
//         overviewStats.assignAll(res.data!);
//         _parsePerfSeries(res.data!);
//       }
//     } catch (e) {
//       debugPrint('Error fetching campaign overview analytics: $e');
//     } finally {
//       isAnalyticsLoading.value = false;
//     }
//   }
//
//   /// GET /api/v1/campaigns/mqtt-status
//   Future<void> fetchMqttStatus() async {
//     try {
//       final res = await _service.getMqttStatus();
//       if (res.success && res.data != null) {
//         mqttStatus.assignAll(res.data!);
//       }
//     } catch (e) {
//       debugPrint('Error fetching mqtt status: $e');
//     }
//   }
//
//   /// Parses 7-day performance series for the bar chart
//   void _parsePerfSeries(Map<String, dynamic> data) {
//     final daily = data['daily'];
//     if (daily is List && daily.isNotEmpty) {
//       final list = <Map<String, dynamic>>[];
//       for (final item in daily) {
//         if (item is Map) {
//           final rawDate = item['date']?.toString() ?? '';
//           final impressions = int.tryParse(item['impressions']?.toString() ?? '0') ?? 0;
//           final playbacks = int.tryParse((item['screens_played'] ?? item['playbacks'])?.toString() ?? '0') ?? 0;
//           list.add({
//             'date': _formatDayLabel(rawDate),
//             'rawDate': rawDate,
//             'impressions': impressions,
//             'playbacks': playbacks,
//           });
//         }
//       }
//       perfSeries.assignAll(list.take(7).toList());
//     } else {
//       perfSeries.clear();
//     }
//   }
//
//   String _formatDayLabel(String rawDate) {
//     if (rawDate.isEmpty) return '—';
//     try {
//       final parsed = DateTime.parse(rawDate);
//       const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
//       return '${months[parsed.month - 1]} ${parsed.day}';
//     } catch (_) {
//       return rawDate.length > 5 ? rawDate.substring(5) : rawDate;
//     }
//   }
//
//   /// GET /api/v1/billing/wallet & invoices & transactions
//   Future<void> fetchBillingData() async {
//     isBillingLoading.value = true;
//     try {
//       final walletRes = await _service.getWalletBalance();
//       if (walletRes.success && walletRes.data != null) {
//         walletData.assignAll(walletRes.data!);
//       }
//
//       final invoicesRes = await _service.getInvoices();
//       if (invoicesRes.success && invoicesRes.data != null) {
//         final d = invoicesRes.data;
//         if (d is List) {
//           invoicesList.assignAll(d);
//         } else if (d is Map && d['rows'] is List) {
//           invoicesList.assignAll(d['rows']);
//         }
//       }
//
//       final txRes = await _service.getTransactions();
//       if (txRes.success && txRes.data != null) {
//         final d = txRes.data;
//         if (d is List) {
//           transactionsList.assignAll(d);
//         } else if (d is Map && d['rows'] is List) {
//           transactionsList.assignAll(d['rows']);
//         }
//       }
//     } catch (e) {
//       debugPrint('Error fetching billing data: $e');
//     } finally {
//       isBillingLoading.value = false;
//     }
//   }
//
//   // ==========================================================
//   // Computed KPI Metrics & UI Helpers
//   // ==========================================================
//
//   String get greetingName {
//     try {
//       if (Get.isRegistered<StorageService>()) {
//         final u = StorageService.to.getUser();
//         if (u != null) {
//           if (u.name != null && u.name!.trim().isNotEmpty) return u.name!.trim();
//           if (u.companyName != null && u.companyName!.trim().isNotEmpty) return u.companyName!.trim();
//         }
//       }
//     } catch (_) {}
//     return 'Advertiser';
//   }
//
//   bool get isMqttConnected {
//     return mqttStatus['mqttConnected'] == true || mqttStatus['brokerConnected'] == true;
//   }
//
//   int get onlineDevicesCount {
//     return int.tryParse((mqttStatus['onlineEdgeDevices'] ?? mqttStatus['onlineDevices'] ?? 0).toString()) ?? 0;
//   }
//
//   int get activeCampaignsCount {
//     if (overviewStats['activeCampaigns'] != null) {
//       return int.tryParse(overviewStats['activeCampaigns'].toString()) ?? 0;
//     }
//     return allCampaigns.where((c) => c.isLive).length;
//   }
//
//   int get totalCampaignsCount {
//     if (overviewStats['totalCampaigns'] != null) {
//       return int.tryParse(overviewStats['totalCampaigns'].toString()) ?? 0;
//     }
//     return allCampaigns.length;
//   }
//
//   int get impressionsDeliveredCount {
//     if (overviewStats['impressionsDelivered'] != null || overviewStats['impressions'] != null) {
//       return int.tryParse((overviewStats['impressionsDelivered'] ?? overviewStats['impressions']).toString()) ?? 0;
//     }
//     int sum = 0;
//     for (final c in allCampaigns) {
//       sum += c.stats?.impressions ?? 0;
//     }
//     return sum;
//   }
//
//   int get screenPlaybacksCount {
//     if (overviewStats['totalPlaybacks'] != null) {
//       return int.tryParse(overviewStats['totalPlaybacks'].toString()) ?? 0;
//     }
//     int sum = 0;
//     for (final c in allCampaigns) {
//       sum += c.stats?.playbacks ?? 0;
//     }
//     return sum;
//   }
//
//   int get qrScansCount {
//     if (overviewStats['totalScans'] != null || overviewStats['scans'] != null) {
//       return int.tryParse((overviewStats['totalScans'] ?? overviewStats['scans']).toString()) ?? 0;
//     }
//     int sum = 0;
//     for (final c in allCampaigns) {
//       sum += c.stats?.qrScans ?? 0;
//     }
//     return sum;
//   }
//
//   double get totalSpentAmount {
//     if (overviewStats['spent'] != null) {
//       return double.tryParse(overviewStats['spent'].toString()) ?? 0.0;
//     }
//     double sum = 0.0;
//     for (final c in allCampaigns) {
//       sum += c.stats?.spend ?? 0.0;
//     }
//     return sum;
//   }
//
//   double get totalBudgetAmount {
//     if (overviewStats['budget'] != null) {
//       return double.tryParse(overviewStats['budget'].toString()) ?? 0.0;
//     }
//     double sum = 0.0;
//     for (final c in allCampaigns) {
//       sum += c.rawBudget ?? 0.0;
//     }
//     return sum;
//   }
//
//   String formatMoney(num amount) {
//     final v = amount.toDouble();
//     if (v >= 10000000) return '₹ ${(v / 10000000).toStringAsFixed(2)}Cr';
//     if (v >= 100000) return '₹ ${(v / 100000).toStringAsFixed(2)}L';
//     if (v >= 1000) return '₹ ${(v / 1000).toStringAsFixed(1)}K';
//     return '₹ ${v.toStringAsFixed(0)}';
//   }
//
//   List<CampaignModel> get recentCampaigns => allCampaigns.take(5).toList();
//
//   // ==========================================================
//   // Lifecycle & Flow Filtering (Tab 2)
//   // ==========================================================
//
//   void setLifecycleTab(String tab) {
//     activeLifecycleTab.value = tab;
//   }
//
//   void selectPipelineStep(int step) {
//     selectedPipelineStep.value = step;
//   }
//
//   void toggleDiagram() {
//     showDiagram.value = !showDiagram.value;
//   }
//
//   void setLifecycleStage(String stage) {
//     activeLifecycleStage.value = stage;
//   }
//
//   int getCountForStage(String stage) {
//     if (stage == 'all') return allCampaigns.length;
//     return allCampaigns.where((c) => c.stageOf == stage).length;
//   }
//
//   List<CampaignModel> get lifecycleCampaigns {
//     final stage = activeLifecycleStage.value.toLowerCase();
//     if (stage == 'all') return allCampaigns.toList();
//     return allCampaigns.where((c) => c.stageOf == stage).toList();
//   }
//
//   /// Dispatches payment link to customer
//   Future<void> sharePaymentLinkToCustomer(CampaignModel c, {String channel = 'all'}) async {
//     busyCampaignId.value = c.id;
//     try {
//       final res = await _service.sharePaymentLink(c.id, {'channel': channel});
//       if (res.success) {
//         Get.snackbar(
//           'Success',
//           'Payment link dispatched to the customer via $channel.',
//           backgroundColor: const Color(0xFF10B981),
//           colorText: Colors.white,
//           snackPosition: SnackPosition.BOTTOM,
//           margin: const EdgeInsets.all(16),
//         );
//         fetchCampaigns();
//       } else {
//         Get.snackbar(
//           'Error',
//           res.message ?? 'Could not send payment link',
//           backgroundColor: const Color(0xFFEF4444),
//           colorText: Colors.white,
//           snackPosition: SnackPosition.BOTTOM,
//           margin: const EdgeInsets.all(16),
//         );
//       }
//     } catch (e) {
//       Get.snackbar(
//         'Error',
//         'Failed to share payment link: $e',
//         backgroundColor: const Color(0xFFEF4444),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.BOTTOM,
//         margin: const EdgeInsets.all(16),
//       );
//     } finally {
//       busyCampaignId.value = '';
//     }
//   }
//
//   /// Channel picker dialog for sharing payment link
//   void openSharePaymentLinkDialog(CampaignModel c) {
//     Get.bottomSheet(
//       Container(
//         padding: const EdgeInsets.all(20),
//         decoration: const BoxDecoration(
//           color: Color(0xFF1E293B),
//           borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Send Payment Link',
//                   style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.close, color: Colors.white70, size: 20),
//                   onPressed: () => Get.back(),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 6),
//             Text(
//               'Campaign: ${c.displayTitle} (${c.displayCode})',
//               style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Select Dispatch Channel:',
//               style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),
//             _buildShareOptionTile(
//               icon: Icons.all_inclusive_rounded,
//               title: 'All Channels (Recommended)',
//               subtitle: 'Dispatches via SMS, Email and WhatsApp simultaneously',
//               color: const Color(0xFF6366F1),
//               onTap: () {
//                 Get.back();
//                 sharePaymentLinkToCustomer(c, channel: 'all');
//               },
//             ),
//             _buildShareOptionTile(
//               icon: Icons.sms_outlined,
//               title: 'SMS Message',
//               subtitle: 'Sends direct checkout SMS to ${c.clientPhone ?? 'client phone'}',
//               color: const Color(0xFF0EA5E9),
//               onTap: () {
//                 Get.back();
//                 sharePaymentLinkToCustomer(c, channel: 'sms');
//               },
//             ),
//             _buildShareOptionTile(
//               icon: Icons.email_outlined,
//               title: 'Email Invoice',
//               subtitle: 'Delivers full tax invoice link to ${c.clientEmail ?? 'client email'}',
//               color: const Color(0xFFF59E0B),
//               onTap: () {
//                 Get.back();
//                 sharePaymentLinkToCustomer(c, channel: 'email');
//               },
//             ),
//             _buildShareOptionTile(
//               icon: Icons.chat_bubble_outline_rounded,
//               title: 'WhatsApp Message',
//               subtitle: 'Sends interactive WhatsApp pay button to client',
//               color: const Color(0xFF10B981),
//               onTap: () {
//                 Get.back();
//                 sharePaymentLinkToCustomer(c, channel: 'whatsapp');
//               },
//             ),
//             const SizedBox(height: 12),
//           ],
//         ),
//       ),
//       isScrollControlled: true,
//     );
//   }
//
//   Widget _buildShareOptionTile({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: const Color(0xFF0F172A),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: const Color(0xFF334155)),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 36,
//               height: 36,
//               decoration: BoxDecoration(
//                 color: color.withValues(alpha: 0.15),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(icon, color: color, size: 20),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
//                   const SizedBox(height: 2),
//                   Text(subtitle, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
//                 ],
//               ),
//             ),
//             const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8), size: 18),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ==========================================================
//   // Navigation & Filtering
//   // ==========================================================
//
//   void switchToBilling() {
//     Get.toNamed(Routes.ADVERTISER_BILLING);
//   }
//
//   void switchToProfile() {
//     tab4Mode.value = 'profile';
//     selectedNavIndex.value = 4;
//   }
//
//   void switchToHelp() {
//     tab4Mode.value = 'help';
//     selectedNavIndex.value = 4;
//   }
//
//   void changeTab(int index) {
//     selectedNavIndex.value = index;
//   }
//
//   void filterCampaigns(String filter) {
//     activeFilter.value = filter;
//   }
//
//   void searchCampaigns(String query) {
//     searchQuery.value = query;
//   }
//
//   void setSort(String sort) {
//     selectedSort.value = sort;
//   }
//
//   int getTabCount(String tab) {
//     if (tab == 'All') return allCampaigns.length;
//     final t = tab.toLowerCase();
//     return allCampaigns.where((c) {
//       final s = c.status.toLowerCase();
//       if (t == 'running') return s == 'live' || s == 'running' || s == 'active';
//       if (t == 'approved') return s == 'approved';
//       if (t == 'scheduled') return s == 'scheduled';
//       if (t == 'draft') return s == 'draft';
//       if (t == 'completed') return s == 'completed';
//       if (t == 'paused') return s == 'paused';
//       if (t == 'under review' || t == 'pending') return s == 'pending_approval' || s == 'pending' || s == 'under review';
//       return s == t;
//     }).length;
//   }
//
//   void _applyFilter() {
//     final filter = activeFilter.value.trim().toLowerCase();
//     final query = searchQuery.value.trim().toLowerCase();
//
//     List<CampaignModel> results = allCampaigns.toList();
//
//     if (filter != 'all') {
//       results = results.where((c) {
//         final s = c.status.toLowerCase();
//         if (filter == 'running' || filter == 'live') {
//           return s == 'live' || s == 'running' || s == 'active';
//         } else if (filter == 'approved') {
//           return s == 'approved';
//         } else if (filter == 'scheduled') {
//           return s == 'scheduled';
//         } else if (filter == 'pending' || filter == 'under review') {
//           return s == 'pending' || s == 'pending_approval' || s == 'under review';
//         } else if (filter == 'completed') {
//           return s == 'completed';
//         } else if (filter == 'paused') {
//           return s == 'paused';
//         } else if (filter == 'draft') {
//           return s == 'draft';
//         }
//         return s == filter;
//       }).toList();
//     }
//
//     if (query.isNotEmpty) {
//       results = results.where((c) {
//         final title = c.displayTitle.toLowerCase();
//         final client = c.displayClient.toLowerCase();
//         final id = c.id.toLowerCase();
//         final code = (c.code ?? '').toLowerCase();
//         final phone = (c.clientPhone ?? '').toLowerCase();
//         final email = (c.clientEmail ?? '').toLowerCase();
//         final brand = (c.brandName ?? '').toLowerCase();
//         return title.contains(query) ||
//             client.contains(query) ||
//             id.contains(query) ||
//             code.contains(query) ||
//             brand.contains(query) ||
//             phone.contains(query) ||
//             email.contains(query);
//       }).toList();
//     }
//
//     if (selectedSort.value == 'Name') {
//       results.sort((a, b) => a.displayTitle.toLowerCase().compareTo(b.displayTitle.toLowerCase()));
//     } else if (selectedSort.value == 'Budget-High') {
//       results.sort((a, b) => (b.rawBudget ?? 0).compareTo(a.rawBudget ?? 0));
//     } else if (selectedSort.value == 'Budget-Low') {
//       results.sort((a, b) => (a.rawBudget ?? 0).compareTo(b.rawBudget ?? 0));
//     } else if (selectedSort.value == 'Screens') {
//       results.sort((a, b) => b.screensCount.compareTo(a.screensCount));
//     }
//
//     filteredCampaigns.assignAll(results);
//     debugPrint('📊 [Campaigns] total=${allCampaigns.length}, filtered=${filteredCampaigns.length}, filter=$filter');
//   }
//
//   // ==========================================================
//   // Quick Campaign Actions
//   // ==========================================================
//
//   Future<void> submitCampaign(String id) async {
//     final res = await _service.submitCampaign(id);
//     if (res.success) {
//       Get.snackbar('success'.tr, 'campaign_submitted_review_msg'.tr,
//           backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
//       fetchCampaigns();
//     } else {
//       Get.snackbar('error_title'.tr, res.message ?? 'campaign_submit_failed_msg'.tr,
//           backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//     }
//   }
//
//   Future<void> startCampaign(String id) async {
//     final res = await _service.startCampaign(id);
//     if (res.success) {
//       Get.snackbar('success'.tr, 'Campaign started successfully',
//           backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
//       fetchCampaigns();
//     } else {
//       Get.snackbar('Error', res.message ?? 'Failed to start campaign',
//           backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//     }
//   }
//
//   Future<void> pauseCampaign(String id) async {
//     final res = await _service.pauseCampaign(id);
//     if (res.success) {
//       Get.snackbar('success'.tr, 'campaign_paused_msg'.tr,
//           backgroundColor: const Color(0xFFF97316), colorText: Colors.white);
//       fetchCampaigns();
//     } else {
//       Get.snackbar('Error', res.message ?? 'Failed to pause campaign',
//           backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//     }
//   }
//
//   Future<void> endCampaign(String id) async {
//     final res = await _service.endCampaign(id);
//     if (res.success) {
//       Get.snackbar('success'.tr, 'Campaign completed successfully',
//           backgroundColor: const Color(0xFF3B82F6), colorText: Colors.white);
//       fetchCampaigns();
//     } else {
//       Get.snackbar('Error', res.message ?? 'Failed to end campaign',
//           backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//     }
//   }
//
//   Future<void> confirmEndCampaign(CampaignModel c) async {
//     final confirmed = await Get.dialog<bool>(
//       AlertDialog(
//         backgroundColor: const Color(0xFF1E293B),
//         title: const Text('End Campaign', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//         content: Text('Are you sure you want to end "${c.displayTitle}"? Broadcast will be permanently stopped.',
//             style: const TextStyle(color: Color(0xFF94A3B8))),
//         actions: [
//           TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
//           TextButton(
//             onPressed: () => Get.back(result: true),
//             child: const Text('End Broadcast', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
//           ),
//         ],
//       ),
//     );
//     if (confirmed == true) {
//       await endCampaign(c.id);
//     }
//   }
//
//   Future<void> deleteCampaign(String id) async {
//     final res = await _service.deleteCampaign(id);
//     if (res.success) {
//       Get.snackbar('success'.tr, 'campaign_deleted_msg'.tr,
//           backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
//       fetchCampaigns();
//     } else {
//       Get.snackbar('Error', res.message ?? 'Failed to delete campaign',
//           backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
//     }
//   }
//
//   Future<void> confirmDeleteCampaign(CampaignModel c) async {
//     final confirmed = await Get.dialog<bool>(
//       AlertDialog(
//         backgroundColor: const Color(0xFF1E293B),
//         title: const Text('Delete Campaign', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//         content: Text('Are you sure you want to delete campaign "${c.displayTitle}"? This action cannot be undone.',
//             style: const TextStyle(color: Color(0xFF94A3B8))),
//         actions: [
//           TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
//           TextButton(
//             onPressed: () => Get.back(result: true),
//             child: const Text('Delete', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
//           ),
//         ],
//       ),
//     );
//     if (confirmed == true) {
//       await deleteCampaign(c.id);
//     }
//   }
//
//   void goToCreateCampaign() {
//     Get.toNamed(Routes.CREATE_CAMPAIGN)?.then((_) => fetchCampaigns());
//   }
//
//   void goToEditCampaign(CampaignModel campaign) {
//     Get.toNamed(Routes.CREATE_CAMPAIGN, arguments: {'campaign': campaign, 'isEdit': true})
//         ?.then((_) => fetchCampaigns());
//   }
//
//   void goToCampaignAnalytics(CampaignModel campaign) {
//     Get.toNamed(Routes.CAMPAIGN_ANALYTICS, arguments: campaign)
//         ?.then((_) => fetchCampaigns());
//   }
//
//   void goToCampaignDetails(CampaignModel campaign) {
//     Get.toNamed(Routes.CAMPAIGN_DETAILS, arguments: campaign)
//         ?.then((_) => fetchCampaigns());
//   }
//
//   void logout() {
//     Get.offAllNamed(Routes.LOGIN);
//   }
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/services/advertiser_service.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import '../../../../../routes/app_routes.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_palette.dart';
import 'package:vmovexa/app/translations/services/localization_service.dart';
import 'package:vmovexa/app/widgets/app_logout_dialog.dart';

class AdvertiserDashboardController extends GetxController {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  final RxInt selectedNavIndex = 0.obs;
  final RxString tab4Mode = 'profile'.obs; // 'profile', 'billing', 'help'
  final RxString selectedReportCampaign = 'csv_all_campaigns'.tr.obs;
  final RxString selectedReportRange = 'all_time'.tr.obs;
  final RxList<String> reportCampaigns = <String>['csv_all_campaigns'.tr].obs;
  final RxList<String> reportRanges = <String>['all_time'.tr].obs;

  void switchToBillingPayment() {
    Get.toNamed(Routes.ADVERTISER_BILLING);
  }

  // Loading & Refreshing States
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isAnalyticsLoading = false.obs;
  final RxBool isBillingLoading = false.obs;

  // Real data state
  final RxInt unreadNotificationCount = 0.obs;
  final RxList<CampaignModel> allCampaigns = <CampaignModel>[].obs;
  final RxList<CampaignModel> filteredCampaigns = <CampaignModel>[].obs;
  final RxMap<String, dynamic> overviewStats = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> mqttStatus = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> perfSeries = <Map<String, dynamic>>[].obs;
  final RxMap<String, dynamic> walletData = <String, dynamic>{}.obs;
  final RxList<dynamic> invoicesList = <dynamic>[].obs;
  final RxList<dynamic> transactionsList = <dynamic>[].obs;

  // Active status category filter pill selection inside Campaigns Tab
  final RxString activeFilter = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();
  final RxString selectedSort = 'Recent'.obs;
  final List<String> statusTabs = [
    'All',
    'Approved',
    'Running',
    'Scheduled',
    'Completed',
    'Paused',
  ];
  final List<String> sortOptions = ['Recent', 'Name', 'Budget-High', 'Budget-Low', 'Screens'];

  String getSortLabel(String sort) {
    switch (sort) {
      case 'Recent':
        return 'sort_recent_first'.tr;
      case 'Name':
        return 'sort_name_az'.tr;
      case 'Budget-High':
        return 'sort_budget_high_low'.tr;
      case 'Budget-Low':
        return 'sort_budget_low_high'.tr;
      case 'Screens':
        return 'sort_most_screens'.tr;
      default:
        return 'sort_recent_first'.tr;
    }
  }

  String getTabLabel(String tab) {
    switch (tab) {
      case 'All':
        return 'tab_all'.tr;
      case 'Approved':
        return 'tab_approved'.tr;
      case 'Running':
        return 'tab_running'.tr;
      case 'Scheduled':
        return 'tab_scheduled'.tr;
      case 'Completed':
        return 'tab_completed'.tr;
      case 'Paused':
        return 'tab_paused'.tr;
      default:
        return tab;
    }
  }

  void clearFilters() {
    searchController.clear();
    searchQuery.value = '';
    activeFilter.value = 'All';
  }

  // Lifecycle & Flow (Tab 2) state
  final RxString activeLifecycleTab = 'pipeline'.obs; // 'pipeline' | 'roles' | 'matrix'
  final RxInt selectedPipelineStep = 1.obs;
  final RxBool showDiagram = true.obs;
  final RxString activeLifecycleStage = 'all'.obs;
  final RxString busyCampaignId = ''.obs;

  AdvertiserService get _service => AdvertiserService.to;
  Worker? _localeWorker;

  @override
  void onInit() {
    super.onInit();
    ever(activeFilter, (_) => _applyFilter());
    ever(searchQuery, (_) => _applyFilter());
    ever(selectedSort, (_) => _applyFilter());
    if (Get.isRegistered<LocalizationService>()) {
      _localeWorker = ever(
        LocalizationService.to.currentLanguage,
        (_) => _refreshPerfSeriesLocale(),
      );
    }
    loadDashboardData();
  }

  @override
  void onClose() {
    _localeWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  void openDrawer() {
    scaffoldKey.currentState?.openDrawer();
  }

  /// Initial load or pull-to-refresh
  Future<void> loadDashboardData({bool isRefresh = false}) async {
    if (isRefresh) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    try {
      await Future.wait([
        fetchCampaigns(),
        fetchOverviewAnalytics(),
        fetchMqttStatus(),
        fetchBillingData(),
        fetchUnreadNotificationCount(),
      ]);
    } catch (e) {
      debugPrint('Error loading advertiser dashboard data: $e');
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  /// Fetch unread notifications count from GET /api/v1/notifications
  Future<void> fetchUnreadNotificationCount() async {
    try {
      final res = await _service.getNotifications(page: 1, limit: 50);
      if (res.success && res.data != null) {
        final count = res.data!.where((n) => !n.isRead.value).length;
        unreadNotificationCount.value = count;
        debugPrint('🔔 [AdvertiserDashboard] Unread notifications: $count');
      }
    } catch (e) {
      debugPrint('❌ [AdvertiserDashboard] Error fetching unread notifications: $e');
    }
  }

  /// GET /api/v1/campaigns
  Future<void> fetchCampaigns() async {
    try {
      final res = await _service.getCampaigns(ownerType: 'advertiser');
      if (res.success && res.data != null) {
        final commercialOnly = res.data!.where((c) {
          final isGov = c.ownerType.toLowerCase() == 'government' ||
              (c.type ?? '').toLowerCase() == 'government_psa';
          return !isGov;
        }).toList();
        allCampaigns.assignAll(commercialOnly);
        _applyFilter();
        _syncReportOptions();
        debugPrint('✅ [Campaigns] loaded ${allCampaigns.length} campaigns');
      } else {
        debugPrint('⚠️ [Campaigns] fetchCampaigns returned: ${res.message}');
      }
    } catch (e, stack) {
      debugPrint('❌ Error fetching campaigns: $e\n$stack');
    }
  }

  void _syncReportOptions() {
    final titles = <String>['csv_all_campaigns'.tr];
    final ranges = <String>['all_time'.tr];
    for (final c in allCampaigns) {
      if (c.displayTitle.isNotEmpty && !titles.contains(c.displayTitle)) {
        titles.add(c.displayTitle);
      }
      if (c.dateRangeText.isNotEmpty && c.dateRangeText != '—' && !ranges.contains(c.dateRangeText)) {
        ranges.add(c.dateRangeText);
      }
    }
    reportCampaigns.assignAll(titles);
    reportRanges.assignAll(ranges);
    if (!titles.contains(selectedReportCampaign.value)) {
      selectedReportCampaign.value = titles.first;
    }
    if (!ranges.contains(selectedReportRange.value)) {
      selectedReportRange.value = ranges.first;
    }
  }

  /// GET /api/v1/campaigns/analytics/overview
  Future<void> fetchOverviewAnalytics() async {
    isAnalyticsLoading.value = true;
    try {
      final res = await _service.getOverviewAnalytics();
      if (res.success && res.data != null) {
        overviewStats.assignAll(res.data!);
        _parsePerfSeries(res.data!);
      }
    } catch (e) {
      debugPrint('Error fetching campaign overview analytics: $e');
    } finally {
      isAnalyticsLoading.value = false;
    }
  }

  /// GET /api/v1/campaigns/mqtt-status
  Future<void> fetchMqttStatus() async {
    try {
      final res = await _service.getMqttStatus();
      if (res.success && res.data != null) {
        mqttStatus.assignAll(res.data!);
      }
    } catch (e) {
      debugPrint('Error fetching mqtt status: $e');
    }
  }

  /// Parses 7-day performance series for the bar chart
  void _parsePerfSeries(Map<String, dynamic> data) {
    final daily = data['daily'];
    if (daily is List && daily.isNotEmpty) {
      final list = <Map<String, dynamic>>[];
      for (final item in daily) {
        if (item is Map) {
          final rawDate = item['date']?.toString() ?? '';
          final impressions = int.tryParse(item['impressions']?.toString() ?? '0') ?? 0;
          final playbacks = int.tryParse((item['screens_played'] ?? item['playbacks'])?.toString() ?? '0') ?? 0;
          list.add({
            'date': formatDayLabel(rawDate),
            'rawDate': rawDate,
            'impressions': impressions,
            'playbacks': playbacks,
          });
        }
      }
      list.sort((a, b) => (a['rawDate'] as String).compareTo(b['rawDate'] as String));
      final lastSeven = list.length > 7 ? list.sublist(list.length - 7) : list;
      perfSeries.assignAll(lastSeven);
    } else {
      perfSeries.clear();
    }
  }

  /// Re-formats cached chart day labels using the currently active locale.
  void _refreshPerfSeriesLocale() {
    if (perfSeries.isEmpty) return;
    perfSeries.assignAll(
      perfSeries.map((entry) {
        final rawDate = entry['rawDate']?.toString() ?? '';
        return {
          ...entry,
          'date': rawDate.isNotEmpty
              ? formatDayLabel(rawDate)
              : (entry['date']?.toString() ?? ''),
        };
      }).toList(),
    );
  }

  /// Formats an ISO/raw day string into a localized short date label.
  String formatDayLabel(String rawDate) {
    if (rawDate.isEmpty) return '—';
    try {
      final parsed = DateTime.parse(rawDate);
      return AdvertiserL10n.formatShortDate(parsed);
    } catch (_) {
      return rawDate.length > 5 ? rawDate.substring(5) : rawDate;
    }
  }

  /// GET /api/v1/billing/wallet & invoices & transactions
  Future<void> fetchBillingData() async {
    isBillingLoading.value = true;
    try {
      final walletRes = await _service.getWalletBalance();
      if (walletRes.success && walletRes.data != null) {
        walletData.assignAll(walletRes.data!);
      }

      final invoicesRes = await _service.getInvoices();
      if (invoicesRes.success && invoicesRes.data != null) {
        final d = invoicesRes.data;
        if (d is List) {
          invoicesList.assignAll(d);
        } else if (d is Map && d['rows'] is List) {
          invoicesList.assignAll(d['rows']);
        }
      }

      final txRes = await _service.getTransactions();
      if (txRes.success && txRes.data != null) {
        final d = txRes.data;
        if (d is List) {
          transactionsList.assignAll(d);
        } else if (d is Map && d['rows'] is List) {
          transactionsList.assignAll(d['rows']);
        }
      }
    } catch (e) {
      debugPrint('Error fetching billing data: $e');
    } finally {
      isBillingLoading.value = false;
    }
  }

  // ==========================================================
  // Computed KPI Metrics & UI Helpers
  // ==========================================================

  String get greetingName {
    try {
      if (Get.isRegistered<StorageService>()) {
        final u = StorageService.to.getUser();
        if (u != null) {
          if (u.name != null && u.name!.trim().isNotEmpty) return u.name!.trim();
          if (u.companyName != null && u.companyName!.trim().isNotEmpty) return u.companyName!.trim();
        }
      }
    } catch (_) {}
    return 'commercial_advertiser_title'.tr;
  }

  bool get isMqttConnected {
    return mqttStatus['mqttConnected'] == true || mqttStatus['brokerConnected'] == true;
  }

  int get onlineDevicesCount {
    return int.tryParse((mqttStatus['onlineEdgeDevices'] ?? mqttStatus['onlineDevices'] ?? 0).toString()) ?? 0;
  }

  int get activeCampaignsCount {
    if (overviewStats['activeCampaigns'] != null) {
      return int.tryParse(overviewStats['activeCampaigns'].toString()) ?? 0;
    }
    return allCampaigns.where((c) => c.isLive).length;
  }

  int get totalCampaignsCount {
    if (overviewStats['totalCampaigns'] != null) {
      return int.tryParse(overviewStats['totalCampaigns'].toString()) ?? 0;
    }
    return allCampaigns.length;
  }

  int get impressionsDeliveredCount {
    if (overviewStats['impressionsDelivered'] != null || overviewStats['impressions'] != null) {
      return int.tryParse((overviewStats['impressionsDelivered'] ?? overviewStats['impressions']).toString()) ?? 0;
    }
    int sum = 0;
    for (final c in allCampaigns) {
      sum += c.stats?.impressions ?? 0;
    }
    return sum;
  }

  int get screenPlaybacksCount {
    if (overviewStats['totalPlaybacks'] != null) {
      return int.tryParse(overviewStats['totalPlaybacks'].toString()) ?? 0;
    }
    int sum = 0;
    for (final c in allCampaigns) {
      sum += c.stats?.playbacks ?? 0;
    }
    return sum;
  }

  int get qrScansCount {
    if (overviewStats['totalScans'] != null || overviewStats['scans'] != null) {
      return int.tryParse((overviewStats['totalScans'] ?? overviewStats['scans']).toString()) ?? 0;
    }
    int sum = 0;
    for (final c in allCampaigns) {
      sum += c.stats?.qrScans ?? 0;
    }
    return sum;
  }

  /// Matches admin panel AdvertiserDashboardPage (`a.totalLeads == null ? null : Number(a.totalLeads)`).
  int? get submittedLeadsCount {
    final raw = overviewStats['totalLeads'];
    if (raw == null) return null;
    return int.tryParse(raw.toString());
  }

  double get totalSpentAmount {
    if (overviewStats['spent'] != null) {
      return double.tryParse(overviewStats['spent'].toString()) ?? 0.0;
    }
    double sum = 0.0;
    for (final c in allCampaigns) {
      sum += c.stats?.spend ?? 0.0;
    }
    return sum;
  }

  double get totalBudgetAmount {
    if (overviewStats['budget'] != null) {
      return double.tryParse(overviewStats['budget'].toString()) ?? 0.0;
    }
    double sum = 0.0;
    for (final c in allCampaigns) {
      sum += c.rawBudget ?? 0.0;
    }
    return sum;
  }

  bool get hasOverviewAnalytics =>
      overviewStats.isNotEmpty &&
      (overviewStats['isOverview'] == true ||
          overviewStats.containsKey('activeCampaigns') ||
          overviewStats.containsKey('impressionsDelivered') ||
          overviewStats.containsKey('impressions'));

  String formatCount(num? count) {
    if (count == null) return '—';
    return NumberFormat('#,##,###', 'en_IN').format(count.round());
  }

  String formatMoney(num? amount) {
    if (amount == null) return '—';
    final v = amount.toDouble();
    if (v >= 100000) return '₹ ${(v / 100000).toStringAsFixed(2)}${'unit_lakh_abbr'.tr}';
    return '₹ ${NumberFormat('#,##,##0.##', 'en_IN').format(v)}';
  }

  List<CampaignModel> get recentCampaigns => allCampaigns.take(5).toList();

  // ==========================================================
  // Lifecycle & Flow Filtering (Tab 2)
  // ==========================================================

  void setLifecycleTab(String tab) {
    activeLifecycleTab.value = tab == 'roles' ? 'roles' : 'pipeline';
  }

  void selectPipelineStep(int step) {
    selectedPipelineStep.value = step;
  }

  void toggleDiagram() {
    showDiagram.value = !showDiagram.value;
  }

  void setLifecycleStage(String stage) {
    activeLifecycleStage.value = stage;
  }

  int getCountForStage(String stage) {
    if (stage == 'all') return allCampaigns.length;
    return allCampaigns.where((c) => c.stageOf == stage).length;
  }

  List<CampaignModel> get lifecycleCampaigns {
    final stage = activeLifecycleStage.value.toLowerCase();
    if (stage == 'all') return allCampaigns.toList();
    return allCampaigns.where((c) => c.stageOf == stage).toList();
  }

  /// Dispatches payment link to customer
  Future<void> sharePaymentLinkToCustomer(CampaignModel c, {String channel = 'all'}) async {
    busyCampaignId.value = c.id;
    try {
      final res = await _service.sharePaymentLink(c.id, {'channel': channel});
      final msg = (res.message != null && res.message!.trim().isNotEmpty) ? res.message!.trim() : null;
      if (res.success) {
        Get.snackbar('success'.tr,
          msg ?? 'payment_link_dispatched_channel'.trParams({'channel': channel}),
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
        fetchCampaigns();
      } else {
        Get.snackbar(
          'error_title'.tr,
          msg ?? 'payment_link_send_failed'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      Get.snackbar(
        'error_title'.tr,
        '${'payment_link_send_failed'.tr}: $e',
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      busyCampaignId.value = '';
    }
  }

  /// Channel picker dialog for sharing payment link
  void openSharePaymentLinkDialog(CampaignModel c) {
    final p = AdvertiserPalette.current;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.dialogBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: p.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'send_payment_link'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: p.iconSecondary, size: 20),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${'campaign_prefix'.tr}: ${c.displayTitle} (${c.displayCode})',
              style: TextStyle(color: p.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Text(
              'select_dispatch_channel'.tr,
              style: TextStyle(color: p.textBody, fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildShareOptionTile(
              p,
              icon: Icons.all_inclusive_rounded,
              title: 'all_channels_rec'.tr,
              subtitle: 'dispatches_sms_email_wa'.tr,
              color: const Color(0xFF6366F1),
              onTap: () {
                Get.back();
                sharePaymentLinkToCustomer(c, channel: 'all');
              },
            ),
            _buildShareOptionTile(
              p,
              icon: Icons.sms_outlined,
              title: 'sms_message'.tr,
              subtitle: '${'send_sms_checkout_link'.tr} (${c.clientPhone ?? '-'})',
              color: const Color(0xFF0EA5E9),
              onTap: () {
                Get.back();
                sharePaymentLinkToCustomer(c, channel: 'sms');
              },
            ),
            _buildShareOptionTile(
              p,
              icon: Icons.email_outlined,
              title: 'email_invoice'.tr,
              subtitle: '${'send_email_invoice_checkout'.tr} (${c.clientEmail ?? '-'})',
              color: const Color(0xFFF59E0B),
              onTap: () {
                Get.back();
                sharePaymentLinkToCustomer(c, channel: 'email');
              },
            ),
            _buildShareOptionTile(
              p,
              icon: Icons.chat_bubble_outline_rounded,
              title: 'whatsapp_message'.tr,
              subtitle: 'sends_interactive_wa'.tr,
              color: const Color(0xFF10B981),
              onTap: () {
                Get.back();
                sharePaymentLinkToCustomer(c, channel: 'whatsapp');
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildShareOptionTile(
    AdvertiserPalette p, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.fieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(color: p.textSecondary, fontSize: 10)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.textSecondary, size: 18),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // Navigation & Filtering
  // ==========================================================

  void switchToBilling() {
    Get.toNamed(Routes.ADVERTISER_BILLING);
  }

  void switchToProfile() {
    tab4Mode.value = 'profile';
    selectedNavIndex.value = 4;
  }

  void switchToHelp() {
    tab4Mode.value = 'help';
    selectedNavIndex.value = 4;
  }

  void changeTab(int index) {
    selectedNavIndex.value = index;
  }

  void filterCampaigns(String filter) {
    activeFilter.value = filter;
  }

  void searchCampaigns(String query) {
    searchQuery.value = query;
  }

  void setSort(String sort) {
    selectedSort.value = sort;
  }

  int getTabCount(String tab) {
    if (tab == 'All') return allCampaigns.length;
    final t = tab.toLowerCase();
    return allCampaigns.where((c) {
      final s = c.status.toLowerCase();
      if (t == 'approved') return s == 'approved' && !c.isScheduledStatus;
      if (t == 'running') return s == 'live' || s == 'running' || s == 'active';
      if (t == 'scheduled') return c.isScheduledStatus;
      if (t == 'completed') return s == 'completed';
      if (t == 'paused') return s == 'paused';
      return s == t;
    }).length;
  }

  void _applyFilter() {
    final filter = activeFilter.value.trim().toLowerCase();
    final query = searchQuery.value.trim().toLowerCase();

    List<CampaignModel> results = allCampaigns.toList();

    if (filter != 'all') {
      results = results.where((c) {
        final s = c.status.toLowerCase();
        if (filter == 'approved') {
          return s == 'approved' && !c.isScheduledStatus;
        } else if (filter == 'running' || filter == 'live') {
          return s == 'live' || s == 'running' || s == 'active';
        } else if (filter == 'scheduled') {
          return c.isScheduledStatus;
        } else if (filter == 'completed') {
          return s == 'completed';
        } else if (filter == 'paused') {
          return s == 'paused';
        }
        return s == filter;
      }).toList();
    }

    if (query.isNotEmpty) {
      results = results.where((c) {
        final title = c.displayTitle.toLowerCase();
        final client = c.displayClient.toLowerCase();
        final id = c.id.toLowerCase();
        final code = (c.code ?? '').toLowerCase();
        final phone = (c.clientPhone ?? '').toLowerCase();
        final email = (c.clientEmail ?? '').toLowerCase();
        final brand = (c.brandName ?? '').toLowerCase();
        final matchesGeo = c.geofences.any(
          (f) => '${f.label} ${f.address}'.toLowerCase().contains(query),
        );
        return matchesGeo ||
            title.contains(query) ||
            client.contains(query) ||
            id.contains(query) ||
            code.contains(query) ||
            brand.contains(query) ||
            phone.contains(query) ||
            email.contains(query);
      }).toList();
    }

    if (selectedSort.value == 'Name') {
      results.sort((a, b) => a.displayTitle.toLowerCase().compareTo(b.displayTitle.toLowerCase()));
    } else if (selectedSort.value == 'Budget-High') {
      results.sort((a, b) => (b.rawBudget ?? 0).compareTo(a.rawBudget ?? 0));
    } else if (selectedSort.value == 'Budget-Low') {
      results.sort((a, b) => (a.rawBudget ?? 0).compareTo(b.rawBudget ?? 0));
    } else if (selectedSort.value == 'Screens') {
      results.sort((a, b) => b.screensCount.compareTo(a.screensCount));
    } else {
      // 'Recent' (Default) - Recent First (Newest created/start date first)
      results.sort((a, b) {
        final bDate = DateTime.tryParse(b.createdAt ?? '') ?? DateTime.tryParse(b.startDate ?? '') ?? DateTime(1970);
        final aDate = DateTime.tryParse(a.createdAt ?? '') ?? DateTime.tryParse(a.startDate ?? '') ?? DateTime(1970);
        return bDate.compareTo(aDate);
      });
    }

    filteredCampaigns.assignAll(results);
    debugPrint('📊 [Campaigns] total=${allCampaigns.length}, filtered=${filteredCampaigns.length}, filter=$filter');
  }

  // ==========================================================
  // Quick Campaign Actions
  // ==========================================================

  Future<void> submitCampaign(String id) async {
    final res = await _service.submitCampaign(id);
    if (res.success) {
      Get.snackbar('success'.tr, 'campaign_submitted_review_msg'.tr,
          backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
      fetchCampaigns();
    } else {
      Get.snackbar('error_title'.tr, res.message ?? 'campaign_submit_failed_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  Future<void> startCampaign(String id, {bool isResume = false}) async {
    if (busyCampaignId.value == id) return;
    busyCampaignId.value = id;
    try {
      final res = await _service.startCampaign(id);
      if (res.success) {
        Get.snackbar(
          'success'.tr,
          isResume ? 'campaign_resumed_live_msg'.tr : 'campaign_started_success'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        await fetchCampaigns();
      } else {
        Get.snackbar(
          'error_title'.tr,
          res.message ?? 'campaign_start_failed'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } finally {
      busyCampaignId.value = '';
    }
  }

  Future<void> pauseCampaign(String id) async {
    if (busyCampaignId.value == id) return;
    busyCampaignId.value = id;
    try {
      final res = await _service.stopCampaign(id);
      if (res.success) {
        Get.snackbar(
          'success'.tr,
          'campaign_paused_msg'.tr,
          backgroundColor: const Color(0xFFF97316),
          colorText: Colors.white,
        );
        await fetchCampaigns();
      } else {
        Get.snackbar(
          'error_title'.tr,
          res.message ?? 'campaign_pause_failed'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } finally {
      busyCampaignId.value = '';
    }
  }

  Future<void> endCampaign(String id) async {
    if (busyCampaignId.value == id) return;
    busyCampaignId.value = id;
    try {
      final res = await _service.endCampaign(id);
      if (res.success) {
        Get.snackbar(
          'success'.tr,
          'campaign_completed_success'.tr,
          backgroundColor: const Color(0xFF3B82F6),
          colorText: Colors.white,
        );
        await fetchCampaigns();
      } else {
        Get.snackbar(
          'error_title'.tr,
          res.message ?? 'campaign_complete_failed'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } finally {
      busyCampaignId.value = '';
    }
  }

  Future<void> confirmEndCampaign(CampaignModel c) async {
    final p = AdvertiserPalette.current;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: p.dialogBg,
        title: Text('end_campaign'.tr, style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold)),
        content: Text('${c.displayTitle}: ${'end_campaign_confirm_desc'.tr}',
            style: TextStyle(color: p.textSecondary)),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('end_broadcast'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await endCampaign(c.id);
    }
  }

  Future<void> deleteCampaign(String id) async {
    final res = await _service.deleteCampaign(id);
    if (res.success) {
      Get.snackbar('success'.tr, 'campaign_deleted_msg'.tr,
          backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
      fetchCampaigns();
    } else {
      Get.snackbar('error_title'.tr, res.message ?? 'campaign_delete_failed'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  Future<void> confirmDeleteCampaign(CampaignModel c) async {
    final p = AdvertiserPalette.current;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: p.dialogBg,
        title: Text('delete_campaign'.tr, style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold)),
        content: Text('delete_campaign_confirm_desc'.tr,
            style: TextStyle(color: p.textSecondary)),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('delete'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await deleteCampaign(c.id);
    }
  }

  void goToCreateCampaign() {
    Get.toNamed(Routes.CREATE_CAMPAIGN)?.then((_) => fetchCampaigns());
  }

  void goToEditCampaign(CampaignModel campaign) {
    Get.toNamed(Routes.CREATE_CAMPAIGN, arguments: {'campaign': campaign, 'isEdit': true})
        ?.then((_) => fetchCampaigns());
  }

  void goToCampaignAnalytics(CampaignModel campaign) {
    Get.toNamed(Routes.CAMPAIGN_ANALYTICS, arguments: campaign)
        ?.then((_) => fetchCampaigns());
  }

  void goToCampaignDetails(CampaignModel campaign) {
    Get.toNamed(Routes.CAMPAIGN_DETAILS, arguments: campaign)
        ?.then((_) => fetchCampaigns());
  }

  void confirmLogout() => showAppLogoutConfirmDialog(logout);

  Future<void> logout() => performAppLogout();
}
