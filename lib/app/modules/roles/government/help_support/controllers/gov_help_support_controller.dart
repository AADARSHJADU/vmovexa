import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/services/government_service.dart';

class GovHelpFaqItem {
  final String? qKey;
  final String? aKey;
  final String? rawQ;
  final String? rawA;

  GovHelpFaqItem({
    this.qKey,
    this.aKey,
    String? q,
    String? a,
  })  : rawQ = q,
        rawA = a;

  String get q => (rawQ != null && rawQ!.isNotEmpty) ? rawQ! : (qKey?.tr ?? '');
  String get a => (rawA != null && rawA!.isNotEmpty) ? rawA! : (aKey?.tr ?? '');
}

class GovHelpGuideItem {
  final String? titleKey;
  final String? descKey;
  final String? rawTitle;
  final String? rawDesc;
  final IconData icon;
  final String? docUrl;
  final String? fileName;

  GovHelpGuideItem({
    this.titleKey,
    this.descKey,
    String? title,
    String? desc,
    required this.icon,
    this.docUrl,
    this.fileName,
  })  : rawTitle = title,
        rawDesc = desc;

  String get title =>
      (rawTitle != null && rawTitle!.isNotEmpty) ? rawTitle! : (titleKey?.tr ?? '');
  String get desc =>
      (rawDesc != null && rawDesc!.isNotEmpty) ? rawDesc! : (descKey?.tr ?? '');

  bool get hasPdf => docUrl != null && docUrl!.trim().isNotEmpty;
}

class GovVideoTutorialItem {
  final String id;
  final String? titleKey;
  final String? categoryKey;
  final String? rawTitle;
  final String? rawCategory;
  final String duration;
  final String? url;

  GovVideoTutorialItem({
    required this.id,
    this.titleKey,
    this.categoryKey,
    String? title,
    String? category,
    required this.duration,
    this.url,
  })  : rawTitle = title,
        rawCategory = category;

  String get title =>
      (rawTitle != null && rawTitle!.isNotEmpty) ? rawTitle! : (titleKey?.tr ?? '');
  String get category => (rawCategory != null && rawCategory!.isNotEmpty)
      ? rawCategory!
      : (categoryKey?.tr ?? '');
}

class GovHelpSupportController extends GetxController {
  final GovernmentService _service = GovernmentService.to;

  // Dynamic API overrides (falls back to .tr getters so locale changes stay reactive)
  final RxnString _apiPageTitle = RxnString();
  final RxnString _apiPageSummary = RxnString();
  final RxnString _apiDeskBadge = RxnString();
  final RxnString _apiDeskDesc = RxnString();

  final RxString contactPhone = '1800-TRANSIT-GOV'.obs;
  final RxString contactEmail = 'civic-desk@vmovexa.com'.obs;

  String get pageTitleText =>
      (_apiPageTitle.value != null && _apiPageTitle.value!.isNotEmpty)
          ? _apiPageTitle.value!
          : 'gov_help.title'.tr;
  String get pageSummaryText =>
      (_apiPageSummary.value != null && _apiPageSummary.value!.isNotEmpty)
          ? _apiPageSummary.value!
          : 'gov_help.summary'.tr;
  String get deskBadgeText =>
      (_apiDeskBadge.value != null && _apiDeskBadge.value!.isNotEmpty)
          ? _apiDeskBadge.value!
          : 'gov_help.desk_badge'.tr;
  String get deskDescText =>
      (_apiDeskDesc.value != null && _apiDeskDesc.value!.isNotEmpty)
          ? _apiDeskDesc.value!
          : 'gov_help.desk_desc'.tr;

  // Data Collections
  final RxList<GovHelpGuideItem> guides = <GovHelpGuideItem>[].obs;
  final RxList<GovHelpFaqItem> allFaqs = <GovHelpFaqItem>[].obs;
  final RxList<GovVideoTutorialItem> videoTutorials = <GovVideoTutorialItem>[].obs;

  final RxInt expandedFaqIndex = (-1).obs;
  final RxString searchQuery = ''.obs;

  final RxBool isLoading = false.obs;

  List<GovHelpFaqItem> get filteredFaqs {
    final q = searchQuery.value.toLowerCase().trim();
    if (q.isEmpty) return allFaqs.toList();
    return allFaqs
        .where((f) => f.q.toLowerCase().contains(q) || f.a.toLowerCase().contains(q))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    _loadDefaults();
    loadHelpContent();
  }

  void _loadDefaults() {
    guides.assignAll([
      GovHelpGuideItem(
        titleKey: 'gov_help.guide1_title',
        descKey: 'gov_help.guide1_desc',
        icon: Icons.article_outlined,
        docUrl: ApiConstants.resolveFileUrl('/uploads/sops/gov-civic-broadcast-sop.pdf'),
        fileName: 'gov-civic-broadcast-sop.pdf',
      ),
      GovHelpGuideItem(
        titleKey: 'gov_help.guide2_title',
        descKey: 'gov_help.guide2_desc',
        icon: Icons.shield_outlined,
        docUrl: ApiConstants.resolveFileUrl('/uploads/sops/gov-disaster-sos-protocol.pdf'),
        fileName: 'gov-disaster-sos-protocol.pdf',
      ),
      GovHelpGuideItem(
        titleKey: 'gov_help.guide3_title',
        descKey: 'gov_help.guide3_desc',
        icon: Icons.directions_bus_outlined,
        docUrl: ApiConstants.resolveFileUrl('/uploads/sops/gov-commuter-density-heatmaps.pdf'),
        fileName: 'gov-commuter-density-heatmaps.pdf',
      ),
      GovHelpGuideItem(
        titleKey: 'gov_help.guide4_title',
        descKey: 'gov_help.guide4_desc',
        icon: Icons.access_time_outlined,
        docUrl: ApiConstants.resolveFileUrl('/uploads/sops/gov-statutory-audit-logs.pdf'),
        fileName: 'gov-statutory-audit-logs.pdf',
      ),
    ]);

    videoTutorials.assignAll([
      GovVideoTutorialItem(
        id: '1',
        titleKey: 'gov_help.guide1_title',
        duration: '4:15',
        categoryKey: 'category_emergency_broadcast',
        url: 'https://vmovexa.com/academy/gov-broadcast-sop',
      ),
      GovVideoTutorialItem(
        id: '2',
        titleKey: 'gov_help.guide2_title',
        duration: '5:30',
        categoryKey: 'gov_help.video_cat_disaster',
        url: 'https://vmovexa.com/academy/gov-disaster-sos',
      ),
      GovVideoTutorialItem(
        id: '3',
        titleKey: 'gov_help.guide3_title',
        duration: '3:50',
        categoryKey: 'transit_analytics',
        url: 'https://vmovexa.com/academy/gov-density-heatmaps',
      ),
      GovVideoTutorialItem(
        id: '4',
        titleKey: 'gov_help.guide4_title',
        duration: '4:45',
        categoryKey: 'gov_help.video_cat_compliance',
        url: 'https://vmovexa.com/academy/gov-statutory-audit',
      ),
    ]);

    allFaqs.assignAll([
      GovHelpFaqItem(
        qKey: 'gov_help.faq1_q',
        aKey: 'gov_help.faq1_a',
      ),
      GovHelpFaqItem(
        qKey: 'gov_help.faq2_q',
        aKey: 'gov_help.faq2_a',
      ),
      GovHelpFaqItem(
        qKey: 'gov_help.faq3_q',
        aKey: 'gov_help.faq3_a',
      ),
      GovHelpFaqItem(
        qKey: 'gov_help.faq4_q',
        aKey: 'gov_help.faq4_a',
      ),
    ]);
  }

  /// Fetch dynamic content from GET /content/help?role=ROLE-GOVT-AGENCY
  Future<void> loadHelpContent() async {
    try {
      isLoading.value = true;
      final res = await _service.getContentPage('help', role: 'ROLE-GOVT-AGENCY');

      if (res.success && res.data != null) {
        final data = res.data is Map ? res.data as Map : {};
        if (data['title'] != null && data['title'].toString().isNotEmpty) {
          _apiPageTitle.value = data['title'].toString();
        }
        if (data['summary'] != null && data['summary'].toString().isNotEmpty) {
          _apiPageSummary.value = data['summary'].toString();
        }

        dynamic rawSections = data['sections'];
        Map sectionsMap = {};
        if (rawSections is Map) {
          sectionsMap = rawSections;
        } else if (rawSections is String && rawSections.trim().startsWith('{')) {
          try {
            sectionsMap = jsonDecode(rawSections);
          } catch (_) {}
        }

        if (sectionsMap['contact'] is Map) {
          final c = sectionsMap['contact'] as Map;
          if (c['badge'] != null && c['badge'].toString().isNotEmpty) {
            _apiDeskBadge.value = c['badge'].toString();
          }
          if (c['description'] != null && c['description'].toString().isNotEmpty) {
            _apiDeskDesc.value = c['description'].toString();
          }
          if (c['phone'] != null && c['phone'].toString().isNotEmpty) contactPhone.value = c['phone'].toString();
          if (c['email'] != null && c['email'].toString().isNotEmpty) contactEmail.value = c['email'].toString();
        }

        if (sectionsMap['guides'] is List && (sectionsMap['guides'] as List).isNotEmpty) {
          final parsedGuides = <GovHelpGuideItem>[];
          for (var item in sectionsMap['guides'] as List) {
            if (item is Map) {
              final rawDocUrl = (item['docUrl'] ?? item['pdfUrl'] ?? item['url'])?.toString();
              final resolvedUrl = ApiConstants.resolveFileUrl(rawDocUrl);
              final iconStr = item['icon']?.toString() ?? '';
              IconData iconData = Icons.article_outlined;
              if (iconStr == 'Document' || iconStr == 'Rocket') {
                iconData = Icons.article_outlined;
              } else if (iconStr == 'Shield' || iconStr == 'Video') {
                iconData = Icons.shield_outlined;
              } else if (iconStr == 'Car' || iconStr == 'Qr') {
                iconData = Icons.directions_bus_outlined;
              } else if (iconStr == 'Clock' || iconStr == 'Receipt') {
                iconData = Icons.access_time_outlined;
              }

              parsedGuides.add(GovHelpGuideItem(
                title: item['title']?.toString() ?? '',
                desc: item['desc']?.toString() ?? item['description']?.toString() ?? '',
                icon: iconData,
                docUrl: resolvedUrl.isNotEmpty ? resolvedUrl : null,
                fileName: item['fileName']?.toString(),
              ));
            }
          }
          if (parsedGuides.isNotEmpty) {
            guides.assignAll(parsedGuides);
          }
        }

        if (sectionsMap['faqs'] is List && (sectionsMap['faqs'] as List).isNotEmpty) {
          final parsed = (sectionsMap['faqs'] as List).map((item) {
            if (item is Map) {
              return GovHelpFaqItem(
                q: item['q']?.toString() ?? item['question']?.toString() ?? '',
                a: item['a']?.toString() ?? item['answer']?.toString() ?? '',
              );
            }
            return GovHelpFaqItem(q: item.toString(), a: '');
          }).where((f) => f.q.isNotEmpty).toList();

          if (parsed.isNotEmpty) {
            allFaqs.assignAll(parsed);
          }
        }
      }
    } catch (e) {
      debugPrint('[GovHelpSupport] Dynamic content error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void filterFaqs(String query) {
    searchQuery.value = query;
    expandedFaqIndex.value = -1;
  }

  void toggleFaq(int index) {
    if (expandedFaqIndex.value == index) {
      expandedFaqIndex.value = -1;
    } else {
      expandedFaqIndex.value = index;
    }
  }

  Future<void> openGuide(GovHelpGuideItem guide) async {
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
          'could_not_open_pdf_err'.trParams({'error': e.toString()}),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withValues(alpha: 0.85),
          colorText: Colors.white,
        );
      }
    } else {
      Get.snackbar(
        'gov_help.no_pdf_attached'.tr,
        guide.title,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orangeAccent.withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    }
  }

  Future<void> openVideoTutorial(GovVideoTutorialItem video) async {
    if (video.url != null && video.url!.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(video.url!.trim());
        final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!launched) {
          await launchUrl(uri, mode: LaunchMode.platformDefault);
        }
      } catch (_) {
        Get.snackbar(
          video.title,
          '${video.category} • ${video.duration}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF2563EB),
          colorText: Colors.white,
        );
      }
    } else {
      Get.snackbar(
        video.title,
        '${video.category} • ${video.duration}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2563EB),
        colorText: Colors.white,
      );
    }
  }

  Future<void> callCivicDesk() async {
    final cleanPhone = contactPhone.value.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    try {
      await launchUrl(uri);
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        cleanPhone,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  Future<void> emailCivicDesk() async {
    final uri = Uri.parse('mailto:${contactEmail.value}?subject=Government%20Authority%20Support%20Inquiry');
    try {
      await launchUrl(uri);
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        contactEmail.value,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }
}
