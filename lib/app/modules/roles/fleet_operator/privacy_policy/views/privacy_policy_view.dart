import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/privacy_policy_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../utils/fleet_op_palette.dart';

class PrivacyPolicyView extends GetView<PrivacyPolicyController> {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    final c = Get.isRegistered<PrivacyPolicyController>()
        ? Get.find<PrivacyPolicyController>()
        : Get.put(PrivacyPolicyController());

    final expectedRole = c.resolveRole();
    if (c.currentRoleCode != expectedRole) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        c.initForCurrentRole();
      });
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'privacy_policy'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 20),
                    onPressed: c.loadPrivacyPolicy,
                    tooltip: 'refresh_policy_tooltip'.tr,
                  ),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: c.loadPrivacyPolicy,
                color: p.indigo,
                backgroundColor: p.cardBg,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Banner Card
                      _buildPrivacyBannerCard(p, c),
                      const SizedBox(height: 18),

                      // Search bar
                      _buildSearchBar(p, c),
                      const SizedBox(height: 18),

                      // Accordion List of dynamic sections
                      _buildAccordionList(p, c),
                      const SizedBox(height: 24),

                      // // Questions Card
                      // _buildQuestionsCard(c),
                      // const SizedBox(height: 24),

                      // // Bottom Acknowledge Button
                      // Container(
                      //   width: double.infinity,
                      //   decoration: BoxDecoration(
                      //     gradient: AppTheme.primaryGradient,
                      //     borderRadius: BorderRadius.circular(10),
                      //   ),
                      //   child: ElevatedButton(
                      //     onPressed: c.acknowledgePolicy,
                      //     style: ElevatedButton.styleFrom(
                      //       backgroundColor: Colors.transparent,
                      //       shadowColor: Colors.transparent,
                      //       padding: const EdgeInsets.symmetric(vertical: 14),
                      //       minimumSize: const Size(double.infinity, 50),
                      //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      //     ),
                      //     child: Text(
                      //       'acknowledge_and_confirm'.tr,
                      //       style: const TextStyle(
                      //         color: Colors.white,
                      //         fontSize: 14,
                      //         fontWeight: FontWeight.bold,
                      //       ),
                      //     ),
                      //   ),
                      // ),
                      // const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyBannerCard(FleetOpPalette p, PrivacyPolicyController c) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.asset("assets/icons/fleet_operator_icons/accountSecureA.svg", width: 36, height: 36),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.pageTitle.value,
                          style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.bluePillBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.blue.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          'v${c.version.value}',
                          style: TextStyle(color: p.blueText, fontSize: 9.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    c.pageSubtitle.value,
                    style: TextStyle(color: p.textSecondary, fontSize: 10.5, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(FleetOpPalette p, PrivacyPolicyController c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.inputBorder),
      ),
      child: TextField(
        onChanged: (val) => c.searchQuery.value = val,
        style: TextStyle(color: p.textPrimary, fontSize: 12),
        decoration: InputDecoration(
          icon: Icon(Icons.search_rounded, color: p.textMuted, size: 18),
          hintText: 'search_privacy_clauses_hint'.tr,
          hintStyle: TextStyle(color: p.textMuted, fontSize: 11),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          suffixIcon: Obx(
            () => c.searchQuery.value.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear_rounded, color: p.iconMuted, size: 16),
                    onPressed: () => c.searchQuery.value = '',
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  Widget _buildAccordionList(FleetOpPalette p, PrivacyPolicyController c) {
    return Obx(() {
      final sectionList = c.filteredSections;

      if (sectionList.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder),
          ),
          child: Center(
            child: Text(
              'no_policy_sections_match'.tr,
              style: TextStyle(color: p.textSecondary, fontSize: 12),
            ),
          ),
        );
      }

      return Container(
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sectionList.length,
          separatorBuilder: (context, index) => Divider(color: p.divider, height: 1),
          itemBuilder: (context, index) {
            final sec = sectionList[index];

            return Obx(() {
              final isExpanded = sec.isExpanded.value;
              return InkWell(
                onTap: () => sec.isExpanded.value = !sec.isExpanded.value,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              sec.title,
                              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Icon(
                            isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                            color: p.textMuted,
                            size: 20,
                          ),
                        ],
                      ),
                      if (isExpanded) ...[
                        const SizedBox(height: 10),
                        Text(
                          sec.content,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11,
                            height: 1.5,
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
    });
  }

  Widget _buildQuestionsCard(FleetOpPalette p, PrivacyPolicyController c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: p.indigoPillBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.mail_outline_rounded, color: p.indigoText, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'questions_data_privacy'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 3),
                Text(
                  'reach_out_dpo_desc'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 10),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.arrow_forward_rounded, color: p.blueText, size: 18),
            onPressed: c.openQuestionsMail,
          ),
        ],
      ),
    );
  }
}
