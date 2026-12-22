import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/services/advertiser_service.dart';
import 'package:vmovexa/app/data/services/finance_service.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';

class TermsSectionItem {
  final String id;
  final String title;
  final String content;
  final RxBool isExpanded;

  TermsSectionItem({
    required this.id,
    required this.title,
    required this.content,
    bool initiallyExpanded = true,
  }) : isExpanded = initiallyExpanded.obs;
}

class TermsConditionsController extends GetxController {
  final RxString pageTitle = 'terms_fleet_title'.tr.obs;
  final RxString pageSubtitle = 'terms_fleet_subtitle'.tr.obs;
  final RxString version = '1.0'.obs;

  final RxList<TermsSectionItem> sections = <TermsSectionItem>[].obs;
  final RxInt expandedIndex = 0.obs; // First clause open by default
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;

  String currentRoleCode = '';

  @override
  void onInit() {
    super.onInit();
    initForCurrentRole();
  }

  void initForCurrentRole() {
    final role = resolveRole();
    currentRoleCode = role;
    _loadDefaults(role);
    loadTermsContent(role: role);
  }

  /// Resolve role from navigation arguments, route parameters, or logged-in user session
  String resolveRole() {
    // 1. Arguments passed via Get.toNamed
    if (Get.arguments != null) {
      if (Get.arguments is Map && Get.arguments['role'] != null) {
        return _mapRole(Get.arguments['role'].toString());
      }
      if (Get.arguments is String && Get.arguments.toString().isNotEmpty) {
        return _mapRole(Get.arguments.toString());
      }
    }

    // 2. Route parameters
    if (Get.parameters['role'] != null && Get.parameters['role']!.isNotEmpty) {
      return _mapRole(Get.parameters['role']!);
    }

    // 3. Current active user role from storage
    if (Get.isRegistered<StorageService>()) {
      final user = StorageService.to.getUser();
      if (user?.role != null && user!.role!.isNotEmpty) {
        return _mapRole(user.role!);
      }
      final currentRole = StorageService.to.getCurrentRole();
      if (currentRole != null && currentRole.isNotEmpty) {
        return _mapRole(currentRole);
      }
    }

    return 'ROLE-FLEET-OPERATOR';
  }

  String _mapRole(String role) {
    final upper = role.toUpperCase().trim();
    if (upper.contains('TECH')) return 'ROLE-CENTRAL-TECH';
    if (upper.contains('DRIVER')) return 'ROLE-DRIVER';
    if (upper.contains('GOVT')) return 'ROLE-GOVT-AGENCY';
    if (upper.contains('ADV')) return 'ROLE-ADVERTISER';
    if (upper.contains('SUPER')) return 'ROLE-SUPER-ADMIN';
    if (upper.contains('FINANCE')) return 'ROLE-FINANCE-OFFICER';
    if (upper.contains('TENANT') || upper.contains('FLEET')) return 'ROLE-FLEET-OPERATOR';
    return role;
  }

  void _loadDefaults([String? role]) {
    final activeRole = role ?? resolveRole();
    final isFinance = activeRole.contains('FINANCE');
    final isTech = activeRole.contains('TECH');
    final isAdv = activeRole.contains('ADV');

    if (isAdv) {
      pageTitle.value = 'terms_adv_title'.tr;
      pageSubtitle.value = 'terms_adv_subtitle'.tr;
      sections.assignAll([
        TermsSectionItem(
          id: '1',
          title: 'terms_adv_sec_1_title'.tr,
          content: 'terms_adv_sec_1_content'.tr,
        ),
        TermsSectionItem(
          id: '2',
          title: 'terms_adv_sec_2_title'.tr,
          content: 'terms_adv_sec_2_content'.tr,
        ),
        TermsSectionItem(
          id: '3',
          title: 'terms_adv_sec_3_title'.tr,
          content: 'terms_adv_sec_3_content'.tr,
        ),
        TermsSectionItem(
          id: '4',
          title: 'terms_adv_sec_4_title'.tr,
          content: 'terms_adv_sec_4_content'.tr,
        ),
        TermsSectionItem(
          id: '5',
          title: 'terms_adv_sec_5_title'.tr,
          content: 'terms_adv_sec_5_content'.tr,
        ),
      ]);
    } else if (isFinance) {
      pageTitle.value = 'terms_fin_title'.tr;
      pageSubtitle.value = 'terms_fin_subtitle'.tr;
      sections.assignAll([
        TermsSectionItem(
          id: '1',
          title: 'terms_fin_sec_1_title'.tr,
          content: 'terms_fin_sec_1_content'.tr,
        ),
        TermsSectionItem(
          id: '2',
          title: 'terms_fin_sec_2_title'.tr,
          content: 'terms_fin_sec_2_content'.tr,
        ),
        TermsSectionItem(
          id: '3',
          title: 'terms_fin_sec_3_title'.tr,
          content: 'terms_fin_sec_3_content'.tr,
        ),
        TermsSectionItem(
          id: '4',
          title: 'terms_fin_sec_4_title'.tr,
          content: 'terms_fin_sec_4_content'.tr,
        ),
        TermsSectionItem(
          id: '5',
          title: 'terms_fin_sec_5_title'.tr,
          content: 'terms_fin_sec_5_content'.tr,
        ),
      ]);
    } else if (isTech) {
      pageTitle.value = 'terms_tech_title'.tr;
      pageSubtitle.value = 'terms_tech_subtitle'.tr;
      sections.assignAll([
        TermsSectionItem(
          id: '1',
          title: 'terms_tech_sec_1_title'.tr,
          content: 'terms_tech_sec_1_content'.tr,
        ),
        TermsSectionItem(
          id: '2',
          title: 'terms_tech_sec_2_title'.tr,
          content: 'terms_tech_sec_2_content'.tr,
        ),
        TermsSectionItem(
          id: '3',
          title: 'terms_tech_sec_3_title'.tr,
          content: 'terms_tech_sec_3_content'.tr,
        ),
        TermsSectionItem(
          id: '4',
          title: 'terms_tech_sec_4_title'.tr,
          content: 'terms_tech_sec_4_content'.tr,
        ),
        TermsSectionItem(
          id: '5',
          title: 'terms_tech_sec_5_title'.tr,
          content: 'terms_tech_sec_5_content'.tr,
        ),
        TermsSectionItem(
          id: '6',
          title: 'terms_tech_sec_6_title'.tr,
          content: 'terms_tech_sec_6_content'.tr,
        ),
      ]);
    } else {
      pageTitle.value = 'terms_fleet_title'.tr;
      pageSubtitle.value = 'terms_fleet_subtitle'.tr;
      sections.assignAll([
        TermsSectionItem(
          id: '1',
          title: 'terms_fleet_sec_1_title'.tr,
          content: 'terms_fleet_sec_1_content'.tr,
        ),
        TermsSectionItem(
          id: '2',
          title: 'terms_fleet_sec_2_title'.tr,
          content: 'terms_fleet_sec_2_content'.tr,
        ),
        TermsSectionItem(
          id: '3',
          title: 'terms_fleet_sec_3_title'.tr,
          content: 'terms_fleet_sec_3_content'.tr,
        ),
        TermsSectionItem(
          id: '4',
          title: 'terms_fleet_sec_4_title'.tr,
          content: 'terms_fleet_sec_4_content'.tr,
        ),
        TermsSectionItem(
          id: '5',
          title: 'terms_fleet_sec_5_title'.tr,
          content: 'terms_fleet_sec_5_content'.tr,
        ),
        TermsSectionItem(
          id: '6',
          title: 'terms_fleet_sec_6_title'.tr,
          content: 'terms_fleet_sec_6_content'.tr,
        ),
      ]);
    }
  }

  /// Load terms content dynamically based on user role
  Future<void> loadTermsContent({String? role}) async {
    final activeRole = role ?? resolveRole();
    currentRoleCode = activeRole;
    try {
      isLoading.value = true;
      dynamic res;
      if (Get.isRegistered<AdvertiserService>() && activeRole.contains('ADV')) {
        res = await AdvertiserService.to.getContentPage('terms', role: activeRole);
      } else if (Get.isRegistered<FinanceService>() && activeRole.contains('FINANCE')) {
        res = await FinanceService.to.getContentPage('terms', role: activeRole);
      } else if (Get.isRegistered<FleetService>()) {
        res = await FleetService.to.getContentPage('terms', role: activeRole);

        // Fallback: If not found and role is technician, try alternate technician role code
        if ((!res.success || res.data == null) && activeRole == 'ROLE-CENTRAL-TECH') {
          final altRes = await FleetService.to.getContentPage('terms', role: 'ROLE-TECHNICIAN');
          if (altRes.success && altRes.data != null) {
            res = altRes;
          }
        }
      } else if (Get.isRegistered<FinanceService>()) {
        res = await FinanceService.to.getContentPage('terms', role: activeRole);
      }

      if (res != null && res.success == true && res.data != null) {
        final data = res.data is Map ? res.data as Map : {};

        if (data['title'] != null && data['title'].toString().isNotEmpty) {
          pageTitle.value = data['title'].toString();
        }
        if (data['summary'] != null && data['summary'].toString().isNotEmpty) {
          pageSubtitle.value = data['summary'].toString();
        }
        if (data['version'] != null) {
          version.value = data['version'].toString();
        }

        dynamic rawSections = data['sections'];
        List parsedList = [];
        if (rawSections is List) {
          parsedList = rawSections;
        } else if (rawSections is String && rawSections.trim().startsWith('[')) {
          try {
            parsedList = jsonDecode(rawSections);
          } catch (_) {}
        } else if (rawSections is Map && rawSections['sections'] is List) {
          parsedList = rawSections['sections'] as List;
        }

        if (parsedList.isNotEmpty) {
          final list = <TermsSectionItem>[];
          for (var i = 0; i < parsedList.length; i++) {
            final item = parsedList[i];
            if (item is Map) {
              list.add(TermsSectionItem(
                id: item['id']?.toString() ?? 'sec-$i',
                title: item['title']?.toString() ?? item['question']?.toString() ?? 'clause_numbered'.trParams({'num': '${i + 1}'}),
                content: item['content']?.toString() ?? item['answer']?.toString() ?? item['body']?.toString() ?? '',
              ));
            }
          }
          if (list.isNotEmpty) {
            sections.assignAll(list);
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading terms: $e');
    } finally {
      isLoading.value = false;
    }
  }

  List<TermsSectionItem> get filteredSections {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return sections;
    return sections.where((sec) {
      return sec.title.toLowerCase().contains(query) || sec.content.toLowerCase().contains(query);
    }).toList();
  }

  void toggleSection(String id) {
    final item = sections.firstWhereOrNull((s) => s.id == id);
    if (item != null) {
      item.isExpanded.value = !item.isExpanded.value;
    }
  }

  void toggleIndex(int index) {
    if (index >= 0 && index < sections.length) {
      sections[index].isExpanded.value = !sections[index].isExpanded.value;
    }
  }

  void openHelpMail() {
    Get.snackbar(
      'terms_legal_support_title'.tr,
      'opening_email_to_msg'.trParams({'email': 'legal@vmovexa.com'}),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF6366F1),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
    );
  }

  void agreeTerms() {
    Get.back();
    final isTech = currentRoleCode.contains('TECH');
    Get.snackbar(
      'terms_acknowledged_title'.tr,
      isTech
          ? 'tech_terms_acknowledged_msg'.tr
          : 'fleet_terms_acknowledged_msg'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
    );
  }
}
