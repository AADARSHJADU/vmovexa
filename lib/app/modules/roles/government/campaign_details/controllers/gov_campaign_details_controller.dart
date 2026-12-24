import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/data/services/government_service.dart';
import 'package:vmovexa/app/modules/roles/government/utils/gov_palette.dart';

class GovCampaignDetailsController extends GetxController {
  final GovernmentService _govService = GovernmentService.to;

  late Rx<GovCampaignModel> campaign;
  final RxString selectedTab = 'all'.obs;
  final RxBool isLoading = false.obs;
  final RxBool isVerifying = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isSendingSms = false.obs;
  final RxBool isSendingEmail = false.obs;

  late TextEditingController clientPhoneController;
  late TextEditingController clientEmailController;

  final RxMap<String, dynamic> mqttStatus = <String, dynamic>{
    'connected': true,
    'broker': 'mqtt://broker.vmovexa.com:1883',
    'onlineDevices': 14,
    'totalDevices': 16,
  }.obs;

  final Rxn<GovCampaignLocationsModel> campaignLocations = Rxn<GovCampaignLocationsModel>();
  final RxBool isLoadingLocations = false.obs;

  final RxnString expandedAdId = RxnString();
  final RxSet<String> expandedPlaylistAdIds = <String>{}.obs;
  final RxSet<String> expandedGeoAdIds = <String>{}.obs;
  final RxSet<String> expandedScheduleAdIds = <String>{}.obs;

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

  String getDayLabel(String day) => GovCampaignModel.localizeDay(day);

  String? extractYouTubeId(String url) {
    final regExp = RegExp(
      r'(?:youtu\.be\/|youtube\.com\/(?:embed\/|v\/|shorts\/|watch\?v=|watch\?.+&v=))([\w-]{11})',
      caseSensitive: false,
    );
    return regExp.firstMatch(url)?.group(1);
  }

  List<GovGeofenceModel> get displayGeofences {
    if (campaignLocations.value != null && campaignLocations.value!.geofences.isNotEmpty) {
      return campaignLocations.value!.geofences;
    }
    if (campaign.value.effectiveGeofences.isNotEmpty) {
      return campaign.value.effectiveGeofences;
    }
    return <GovGeofenceModel>[];
  }

  int get eligibleDevicesCount {
    if (campaignLocations.value != null && campaignLocations.value!.eligibleDevices > 0) {
      return campaignLocations.value!.eligibleDevices;
    }
    final summary = campaign.value.deliverySummary;
    if (summary != null) {
      final ready = summary['ready_devices'] ?? summary['eligible_devices'] ?? summary['eligibleDevices'];
      if (ready != null) {
        final parsed = int.tryParse(ready.toString());
        if (parsed != null && parsed > 0) return parsed;
      }
    }
    return campaign.value.totalScreens > 0 ? campaign.value.totalScreens : 24;
  }

  int get supportedDevicesCount {
    if (campaignLocations.value != null && campaignLocations.value!.supportedDevices > 0) {
      return campaignLocations.value!.supportedDevices;
    }
    final summary = campaign.value.deliverySummary;
    if (summary != null) {
      final supp = summary['supported_devices'] ?? summary['supportedDevices'];
      if (supp != null) {
        final parsed = int.tryParse(supp.toString());
        if (parsed != null && parsed > 0) return parsed;
      }
    }
    final elig = eligibleDevicesCount;
    return elig > 0 ? (elig * 0.85).round() : 20;
  }

  int get insideVehiclesCount {
    if (campaignLocations.value != null && campaignLocations.value!.insideCount > 0) {
      return campaignLocations.value!.insideCount;
    }
    final summary = campaign.value.deliverySummary;
    if (summary != null) {
      final inside = summary['inside_vehicles'] ?? summary['insideVehicles'];
      if (inside != null) {
        final parsed = int.tryParse(inside.toString());
        if (parsed != null) return parsed;
      }
    }
    return 7;
  }

  Future<void> fetchCampaignLocations(String id) async {
    isLoadingLocations.value = true;
    try {
      final res = await _govService.getCampaignLocations(id);
      if (res.success && res.data != null) {
        campaignLocations.value = res.data;
      }
    } catch (e) {
      debugPrint('[GovCampaignDetailsController] error fetching campaign locations: $e');
    } finally {
      isLoadingLocations.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    clientPhoneController = TextEditingController();
    clientEmailController = TextEditingController();
    _initializeCampaignFromArgs();
  }

  @override
  void onClose() {
    clientPhoneController.dispose();
    clientEmailController.dispose();
    super.onClose();
  }

  void _initializeCampaignFromArgs() {
    final dynamic arg = Get.arguments;
    if (arg != null) {
      if (arg is GovCampaignModel) {
        campaign = Rx<GovCampaignModel>(arg);
        _syncControllers(campaign.value);
        if (campaign.value.id != null && campaign.value.id!.isNotEmpty) {
          fetchCampaignDetails(campaign.value.id!);
        }
        return;
      } else if (arg is Map && arg['campaign'] is GovCampaignModel) {
        campaign = Rx<GovCampaignModel>(arg['campaign'] as GovCampaignModel);
        _syncControllers(campaign.value);
        if (campaign.value.id != null && campaign.value.id!.isNotEmpty) {
          fetchCampaignDetails(campaign.value.id!);
        }
        return;
      } else if (arg is Map && (arg['campaignId'] != null || arg['id'] != null)) {
        final idStr = (arg['campaignId'] ?? arg['id']).toString().trim();
        if (idStr.isNotEmpty) {
          campaign = Rx<GovCampaignModel>(
            GovCampaignModel(
              id: idStr,
              title: 'gov_analytics.campaign_v0'.trParams({'v0': idStr}),
            ),
          );
          fetchCampaignDetails(idStr);
          return;
        }
      } else if (arg is String && arg.trim().isNotEmpty) {
        final idStr = arg.trim();
        campaign = Rx<GovCampaignModel>(
          GovCampaignModel(
            id: idStr,
            title: 'gov_analytics.campaign_v0'.trParams({'v0': idStr}),
          ),
        );
        fetchCampaignDetails(idStr);
        return;
      }
    }

    // Default fallback
    campaign = Rx<GovCampaignModel>(
      GovCampaignModel(
        id: 'GOV-DEFAULT-01',
        title: 'gov_campaign_details.fallback_title'.tr,
        description: 'gov_campaign_details.fallback_desc'.tr,
        category: 'Public Awareness',
        status: 'approved',
        priority: 'high',
        targetArea: 'gov_campaign_details.fallback_target_area'.tr,
        impressions: 4200,
        reach: 3100,
        clicks: 340,
        qrScansCount: 890,
        qrUniqueScanners: 620,
        qrScanRate: '2.8%',
      ),
    );
    _syncControllers(campaign.value);
  }

  void _syncControllers(GovCampaignModel c) {
    if (c.clientPhone != null && c.clientPhone!.isNotEmpty) {
      clientPhoneController.text = c.clientPhone!;
    }
    if (c.clientEmail != null && c.clientEmail!.isNotEmpty) {
      clientEmailController.text = c.clientEmail!;
    }
  }

  Future<void> fetchCampaignDetails(String id) async {
    isLoading.value = true;
    try {
      final res = await _govService.getCampaign(id);
      if (res.success && res.data != null) {
        campaign.value = res.data!;
        _syncControllers(res.data!);
      }

      // Fetch tracking telemetry
      final trackingRes = await _govService.getCampaignTracking(id);
      if (trackingRes.success && trackingRes.data != null) {
        final tracking = trackingRes.data!;
        final vehicles = tracking.vehicles;
        final total = vehicles.length;
        final active = vehicles.where((v) => v.isActive).length;
        mqttStatus.assignAll({
          'connected': true,
          'broker': 'mqtt://broker.vmovexa.com:1883',
          'onlineDevices': active > 0 ? active : total,
          'totalDevices': total > 0 ? total : campaign.value.totalScreens,
        });
      }

      // Fetch live geofence locations if geofence campaign
      if (campaign.value.isGeofence) {
        fetchCampaignLocations(id);
      }
    } catch (e) {
      debugPrint('[GovCampaignDetailsController] error fetching campaign details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void updateTab(String tab) {
    selectedTab.value = tab;
  }

  Future<void> handleVerifyCampaign() async {
    final campId = campaign.value.id;
    if (campId == null || campId.isEmpty) return;
    if (isVerifying.value) return;

    isVerifying.value = true;
    try {
      final res = await _govService.approveCampaign(campId);
      if (res.success) {
        Get.snackbar(
          'gov_campaign_details.broadcast_approved'.tr,
          'gov_campaign_details.broadcast_approved_msg'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await fetchCampaignDetails(campId);
      } else {
        Get.snackbar(
          'common.error'.tr,
          res.message ?? 'verification_failed'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'common.error'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isVerifying.value = false;
    }
  }

  Future<void> handleSubmitCampaign() async {
    final campId = campaign.value.id;
    if (campId == null || campId.isEmpty) return;
    if (isSubmitting.value) return;

    isSubmitting.value = true;
    try {
      final res = await _govService.submitCampaign(campId);
      if (res.success) {
        Get.snackbar(
          'gov_campaign_details.submitted_title'.tr,
          'gov_campaign_details.submitted_msg'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await fetchCampaignDetails(campId);
      } else {
        Get.snackbar(
          'common.error'.tr,
          res.message ?? 'submission_failed'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'common.error'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> handleStartCampaign() async {
    final campId = campaign.value.id;
    if (campId == null || campId.isEmpty) return;

    try {
      final res = await _govService.startCampaign(campId);
      if (res.success) {
        Get.snackbar(
          'gov_campaign_details.broadcast_resumed'.tr,
          'gov_campaign_details.broadcast_resumed_msg'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await fetchCampaignDetails(campId);
      } else {
        Get.snackbar(
          'common.error'.tr,
          res.message ?? 'failed_start_broadcast'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'common.error'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  Future<void> handlePauseCampaign() async {
    final campId = campaign.value.id;
    if (campId == null || campId.isEmpty) return;

    try {
      final res = await _govService.pauseCampaign(campId);
      if (res.success) {
        Get.snackbar(
          'gov_campaign_details.broadcast_paused'.tr,
          'gov_campaign_details.broadcast_paused_msg'.tr,
          backgroundColor: const Color(0xFFF59E0B),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await fetchCampaignDetails(campId);
      } else {
        Get.snackbar(
          'common.error'.tr,
          res.message ?? 'failed_pause_broadcast'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'common.error'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  Future<void> handleEndCampaign() async {
    final campId = campaign.value.id;
    if (campId == null || campId.isEmpty) return;

    final p = GovPalette.current;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: p.dialogBg,
        title: Text(
          'gov_campaign_details.end_ad_confirm_title'.tr,
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: SingleChildScrollView(
          child: Text(
            'gov_campaign_details.end_ad_confirm_desc'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 13),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('common.cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textBody)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () => Get.back(result: true),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('gov_campaign_details.end_ad'.tr, maxLines: 1, style: const TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final res = await _govService.endCampaign(campId);
        if (res.success) {
          Get.snackbar(
            'gov_campaign_details.campaign_ended'.tr,
            'gov_campaign_details.campaign_ended_msg'.tr,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
          await fetchCampaignDetails(campId);
        } else {
          Get.snackbar('common.error'.tr, res.message ?? 'failed_end_campaign_msg'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        }
      } catch (e) {
        Get.snackbar('common.error'.tr, e.toString(), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    }
  }

  Future<void> handleDeleteCampaign() async {
    final campId = campaign.value.id;
    if (campId == null || campId.isEmpty) return;

    final p = GovPalette.current;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: p.dialogBg,
        title: Text(
          'gov_campaign_details.delete_confirm_title'.tr,
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: SingleChildScrollView(
          child: Text(
            'gov_campaign_details.delete_confirm_desc'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 13),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('common.cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textBody)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () => Get.back(result: true),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('common.delete'.tr, maxLines: 1, style: const TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final res = await _govService.deleteCampaign(campId);
        if (res.success) {
          Get.back();
          Get.snackbar('common.success'.tr, 'gov_campaign_details.campaign_deleted_msg'.tr, backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
        } else {
          Get.snackbar('common.error'.tr, res.message ?? 'delete_failed'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        }
      } catch (e) {
        Get.snackbar('common.error'.tr, e.toString(), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    }
  }

  Future<void> handleSendSms() async {
    final phone = clientPhoneController.text.trim();
    if (phone.isEmpty) {
      Get.snackbar('common.notice'.tr, 'gov_campaign_details.enter_phone_notice'.tr, backgroundColor: const Color(0xFFF59E0B), colorText: Colors.white);
      return;
    }
    if (isSendingSms.value) return;

    isSendingSms.value = true;
    try {
      final res = await _govService.sharePaymentLink(
        campaign.value.id ?? '',
        {'recipientPhone': phone, 'channel': 'sms'},
      );
      final msg = (res.message != null && res.message!.trim().isNotEmpty) ? res.message!.trim() : null;
      if (res.success) {
        Get.snackbar(
          'common.success'.tr,
          msg ?? 'gov_campaign_details.sms_sent_success'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'common.error'.tr,
          msg ?? 'payment_link_send_failed'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'common.error'.tr,
        '${'payment_link_send_failed'.tr}: $e',
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSendingSms.value = false;
    }
  }

  Future<void> handleSendEmail() async {
    final email = clientEmailController.text.trim();
    if (email.isEmpty) {
      Get.snackbar('common.notice'.tr, 'gov_campaign_details.enter_email_notice'.tr, backgroundColor: const Color(0xFFF59E0B), colorText: Colors.white);
      return;
    }
    if (isSendingEmail.value) return;

    isSendingEmail.value = true;
    try {
      final res = await _govService.sharePaymentLink(
        campaign.value.id ?? '',
        {'recipientEmail': email, 'channel': 'email'},
      );
      final msg = (res.message != null && res.message!.trim().isNotEmpty) ? res.message!.trim() : null;
      if (res.success) {
        Get.snackbar(
          'common.success'.tr,
          msg ?? 'gov_campaign_details.email_sent_success'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'common.error'.tr,
          msg ?? 'payment_link_send_failed'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'common.error'.tr,
        '${'payment_link_send_failed'.tr}: $e',
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSendingEmail.value = false;
    }
  }

  Future<void> handleShareWhatsapp() async {
    final c = campaign.value;
    final total = c.totalAmount > 0 ? c.totalAmount.round() : c.baseBudget.round();
    final cleanPhone = clientPhoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final formattedPhone = cleanPhone.length == 10 ? '91$cleanPhone' : cleanPhone;
    final recipientName = (c.clientName != null && c.clientName!.trim().isNotEmpty)
        ? c.clientName!.trim()
        : 'customer_fallback'.tr;
    final message = Uri.encodeComponent(
      'gov_campaign_details.wa_share_msg'.trParams({
        'name': recipientName,
        'amount': '$total',
        'title': c.displayName,
        'url': c.publicCheckoutUrl,
      }),
    );

    final urlString = formattedPhone.isNotEmpty
        ? 'https://api.whatsapp.com/send?phone=$formattedPhone&text=$message'
        : 'https://api.whatsapp.com/send?text=$message';

    try {
      final uri = Uri.parse(urlString);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await Clipboard.setData(ClipboardData(text: c.publicCheckoutUrl));
        Get.snackbar('common.copied'.tr, 'gov_campaign_details.url_copied_msg'.tr, backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: c.publicCheckoutUrl));
      Get.snackbar('common.copied'.tr, 'gov_campaign_details.url_copied_msg'.tr, backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
    }
  }

  Future<void> handleCopyCheckoutUrl() async {
    final url = campaign.value.publicCheckoutUrl;
    await Clipboard.setData(ClipboardData(text: url));
    Get.snackbar(
      'common.copied'.tr,
      'gov_campaign_details.checkout_url_copied'.tr,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> handleCopyQrUrl() async {
    final url = campaign.value.trackingGatewayUrl;
    await Clipboard.setData(ClipboardData(text: url));
    Get.snackbar(
      'common.copied'.tr,
      'gov_campaign_details.qr_url_copied'.tr,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> handleShareQr() async {
    await handleCopyQrUrl();
  }

  Future<void> handleOpenUrl(String url) async {
    debugPrint('[GovCampaignDetailsController] opening url: $url');
    if (url.isEmpty) return;
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('[GovCampaignDetailsController] error launching url: $e');
    }
  }
}
