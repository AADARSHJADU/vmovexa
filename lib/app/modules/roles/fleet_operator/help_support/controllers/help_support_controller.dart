import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/routes/app_routes.dart';

class HelpFaqItem {
  final String question;
  final String answer;

  HelpFaqItem({required this.question, required this.answer});
}

class HelpGuideItem {
  final String title;
  final String desc;
  final String icon;
  final String? docUrl;
  final String? fileName;

  HelpGuideItem({
    required this.title,
    required this.desc,
    required this.icon,
    this.docUrl,
    this.fileName,
  });

  bool get hasPdf => docUrl != null && docUrl!.trim().isNotEmpty;
}

class HelpSupportController extends GetxController {
  final RxString pageTitle = 'Fleet Operations Help & Documentation'.obs;
  final RxString pageSummary = 'Master vehicle telemetry tracking, IoT GPS device installation, and operational fleet analytics.'.obs;
  final RxString supportEmail = 'support@vmovexa.com'.obs;
  final RxString supportPhone = '+91 98765 43210'.obs;
  final RxString supportHours = '24/7 Priority Support'.obs;
  final RxString bannerTitle = "We're Here to Help!".obs;
  final RxString bannerDescription = 'Get dedicated assistance for IoT GPS binding, vehicle telemetry issues, and dispatch inquiries.'.obs;

  final RxList<HelpFaqItem> faqs = <HelpFaqItem>[].obs;
  final RxList<HelpGuideItem> guides = <HelpGuideItem>[].obs;
  final RxInt expandedFaqIndex = (-1).obs;
  final RxString searchQuery = ''.obs;

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadDefaults();
    loadHelpContent();
  }

  void _loadDefaults() {
    guides.assignAll([
      HelpGuideItem(title: 'Fleet SOP Manual', desc: 'Depot dispatch & driver shifts', icon: 'Document'),
      HelpGuideItem(title: 'IoT GPS Pairing Guide', desc: 'CAN-bus & OBD-II telemetry binding', icon: 'Car'),
      HelpGuideItem(title: 'Emergency Protocols', desc: 'Accident and breakdown management', icon: 'Shield'),
      HelpGuideItem(title: 'Ad Screen Uptime SOP', desc: 'HDMI player & cache troubleshooting', icon: 'Clock'),
    ]);

    faqs.assignAll([
      HelpFaqItem(
        question: 'How do I bind a new IoT GPS tracker to a vehicle?',
        answer: 'Go to Fleet Vehicles, select "Bind Device", scan or enter the 15-digit IMEI number, and trigger an ignition test to verify live telemetry handshake.',
      ),
      HelpFaqItem(
        question: 'What triggers automated speed violation alerts?',
        answer: 'Vehicles exceeding 60 km/h in urban zones or 80 km/h on transit corridors for more than 15 continuous seconds trigger instant telemetry alerts to the fleet supervisor.',
      ),
      HelpFaqItem(
        question: 'How are ad playback impressions verified?',
        answer: 'The RK3588 display matrix registers GPS-tagged proof-of-play timestamps every time a campaign slot completes, syncing records via MQTT to the analytics engine.',
      ),
      HelpFaqItem(
        question: 'How do I reassign an active vehicle to a different depot?',
        answer: 'Open Vehicle Profile > Actions > Transfer Depot, choose the target depot, and confirm handover with both depot dispatchers.',
      ),
    ]);
  }

  /// Fetch dynamic content from GET /content/help?role=ROLE-FLEET-OPERATOR
  Future<void> loadHelpContent() async {
    try {
      isLoading.value = true;
      if (Get.isRegistered<FleetService>()) {
        final res = await FleetService.to.getContentPage('help', role: 'ROLE-FLEET-OPERATOR');

        if (res.success && res.data != null) {
          final pageData = res.data is Map ? res.data as Map : {};

          if (pageData['title'] != null && pageData['title'].toString().isNotEmpty) {
            pageTitle.value = pageData['title'].toString();
          }
          if (pageData['summary'] != null && pageData['summary'].toString().isNotEmpty) {
            pageSummary.value = pageData['summary'].toString();
          }

          dynamic rawSections = pageData['sections'];
          Map sectionsMap = {};
          if (rawSections is Map) {
            sectionsMap = rawSections;
          } else if (rawSections is String && rawSections.trim().startsWith('{')) {
            try {
              sectionsMap = jsonDecode(rawSections);
            } catch (_) {}
          }

          // Parse contact details
          if (sectionsMap['contact'] is Map) {
            final c = sectionsMap['contact'] as Map;
            if (c['title'] != null) bannerTitle.value = c['title'].toString();
            if (c['description'] != null) bannerDescription.value = c['description'].toString();
            if (c['badge'] != null) supportHours.value = c['badge'].toString();
            if (c['email'] != null) supportEmail.value = c['email'].toString();
            if (c['phone'] != null) supportPhone.value = c['phone'].toString();
          }

          // Parse guides with docUrl / pdfUrl / fileName
          if (sectionsMap['guides'] is List && (sectionsMap['guides'] as List).isNotEmpty) {
            final list = <HelpGuideItem>[];
            for (var g in sectionsMap['guides'] as List) {
              if (g is Map) {
                final rawDocUrl = (g['docUrl'] ?? g['pdfUrl'] ?? g['url'])?.toString();
                final resolvedUrl = ApiConstants.resolveFileUrl(rawDocUrl);
                list.add(HelpGuideItem(
                  title: g['title']?.toString() ?? '',
                  desc: g['desc']?.toString() ?? g['description']?.toString() ?? '',
                  icon: g['icon']?.toString() ?? 'Document',
                  docUrl: resolvedUrl.isNotEmpty ? resolvedUrl : null,
                  fileName: g['fileName']?.toString(),
                ));
              }
            }
            if (list.isNotEmpty) guides.assignAll(list);
          }

          // Parse FAQs
          if (sectionsMap['faqs'] is List && (sectionsMap['faqs'] as List).isNotEmpty) {
            final list = <HelpFaqItem>[];
            for (var f in sectionsMap['faqs'] as List) {
              if (f is Map) {
                list.add(HelpFaqItem(
                  question: f['q']?.toString() ?? f['title']?.toString() ?? f['question']?.toString() ?? '',
                  answer: f['a']?.toString() ?? f['content']?.toString() ?? f['answer']?.toString() ?? '',
                ));
              }
            }
            if (list.isNotEmpty) faqs.assignAll(list);
          } else if (rawSections is List && rawSections.isNotEmpty) {
            // In case sections is array of items
            final list = <HelpFaqItem>[];
            for (var item in rawSections) {
              if (item is Map) {
                list.add(HelpFaqItem(
                  question: item['title']?.toString() ?? item['q']?.toString() ?? '',
                  answer: item['content']?.toString() ?? item['a']?.toString() ?? '',
                ));
              }
            }
            if (list.isNotEmpty) faqs.assignAll(list);
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching help content: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<HelpFaqItem> get filteredFaqs {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return faqs;
    return faqs.where((f) {
      return f.question.toLowerCase().contains(query) || f.answer.toLowerCase().contains(query);
    }).toList();
  }

  void toggleFaq(int index) {
    if (expandedFaqIndex.value == index) {
      expandedFaqIndex.value = -1;
    } else {
      expandedFaqIndex.value = index;
    }
  }

  void goToSupportHistory() {
    Get.toNamed(Routes.SUPPORT_HISTORY);
  }

  void openEmail() {
    Get.snackbar(
      'email_support_desk_title'.tr,
      'opening_email_to_msg'.trParams({'email': supportEmail.value}),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF6366F1),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
    );
  }

  void openCall() {
    Get.snackbar(
      'hotline_support_24_7'.tr,
      'dialing_priority_helpline_msg'.trParams({'phone': supportPhone.value}),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
    );
  }

  void openWhatsapp() {
    Get.snackbar(
      'whatsapp_support_title'.tr,
      'connecting_whatsapp_msg'.trParams({'phone': supportPhone.value}),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
    );
  }

  Future<void> openGuide(HelpGuideItem guide) async {
    final url = guide.docUrl;
    if (url != null && url.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(url.trim());
        final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!launched) {
          await launchUrl(uri, mode: LaunchMode.platformDefault);
        }
      } catch (e) {
        Get.snackbar(
          'error'.tr,
          'Could not open PDF: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withValues(alpha: 0.85),
          colorText: Colors.white,
        );
      }
    } else {
      Get.snackbar(
        'no_pdf_attached'.tr,
        'no_pdf_attached_desc'.trParams({'title': guide.title}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orangeAccent.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    }
  }
}
