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
  final RxString pageTitle = 'help_fleet_page_title'.tr.obs;
  final RxString pageSummary = 'help_fleet_page_summary'.tr.obs;
  final RxString supportEmail = 'support@vmovexa.com'.obs;
  final RxString supportPhone = '+91 98765 43210'.obs;
  final RxString supportHours = 'help_support_hours_247'.tr.obs;
  final RxString bannerTitle = 'help_banner_title'.tr.obs;
  final RxString bannerDescription = 'help_banner_desc'.tr.obs;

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
      HelpGuideItem(title: 'help_guide_sop_title'.tr, desc: 'help_guide_sop_desc'.tr, icon: 'Document'),
      HelpGuideItem(title: 'help_guide_gps_title'.tr, desc: 'help_guide_gps_desc'.tr, icon: 'Car'),
      HelpGuideItem(title: 'help_guide_emergency_title'.tr, desc: 'help_guide_emergency_desc'.tr, icon: 'Shield'),
      HelpGuideItem(title: 'help_guide_ad_uptime_title'.tr, desc: 'help_guide_ad_uptime_desc'.tr, icon: 'Clock'),
    ]);

    faqs.assignAll([
      HelpFaqItem(
        question: 'help_faq_1_q'.tr,
        answer: 'help_faq_1_a'.tr,
      ),
      HelpFaqItem(
        question: 'help_faq_2_q'.tr,
        answer: 'help_faq_2_a'.tr,
      ),
      HelpFaqItem(
        question: 'help_faq_3_q'.tr,
        answer: 'help_faq_3_a'.tr,
      ),
      HelpFaqItem(
        question: 'help_faq_4_q'.tr,
        answer: 'help_faq_4_a'.tr,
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
          'could_not_open_pdf_err'.trParams({'error': '$e'}),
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
