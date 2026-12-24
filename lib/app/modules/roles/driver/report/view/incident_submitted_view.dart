import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/report/controller/report_incident_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/report/model/incident_type_model.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import '../../../../../theme/app_theme.dart';

class IncidentSubmittedView extends GetView<ReportIncidentController> {
  const IncidentSubmittedView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        controller.onGoToHome();
      },
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  children: [
                    _buildHeader(p),
                    const SizedBox(height: 18),
                    _buildStepper(),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  children: [
                    _buildSuccessBadge(p),
                    const SizedBox(height: 16),
                    Text(
                      'incident_reported_success'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'thank_you_keep_ops_safe'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildDetailsCard(p),
                    const SizedBox(height: 16),
                    _buildWhatsNextCard(p),
                  ],
                ),
              ),
              _buildFooterButtons(p),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(DriverPalette p) {
    return Row(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: controller.onGoToHome,
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Icon(Icons.arrow_back, color: p.iconPrimary),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'report_incident'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'incident_submitted_success_sub'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textMuted, fontSize: 11.5),
              ),
            ],
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
          child: const Icon(Icons.assignment_outlined, color: Colors.white, size: 20),
        ),
      ],
    );
  }

  // ---------------- Stepper (all steps completed) ----------------
  Widget _buildStepper() {
    return Row(
      children: List.generate(controller.stepLabels.length, (index) {
        final isLast = index == controller.stepLabels.length - 1;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.primaryGradient,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.stepLabels[index],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.gradientBlue,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: SizedBox(
                    width: 14,
                    child: Divider(color: AppTheme.gradientBlue, thickness: 1.5),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  // ---------------- Success badge (report icon + ring + decorative dots) ----------------
  Widget _buildSuccessBadge(DriverPalette p) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ..._buildDots(p),
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.gradientBlue.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: ShaderMask(
              shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
              child: const Icon(
                Icons.assignment_turned_in_outlined,
                color: Colors.white,
                size: 34,
              ),
            ),
          ),
          Positioned(
            bottom: 4,
            right: 4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: p.green,
                shape: BoxShape.circle,
                border: Border.all(color: p.bg, width: 2),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 12),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDots(DriverPalette p) {
    const positions = [
      Alignment(-0.85, -0.65),
      Alignment(0.9, -0.5),
      Alignment(-0.95, 0.25),
      Alignment(0.8, 0.7),
      Alignment(-0.3, 0.95),
    ];
    return positions
        .map(
          (a) => Align(
            alignment: a,
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: p.blue.withValues(alpha: 0.8),
                shape: BoxShape.circle,
              ),
            ),
          ),
        )
        .toList();
  }

  // ---------------- Details card ----------------
  Widget _buildDetailsCard(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Obx(
        () => Column(
          children: [
            _detailRow(
              p: p,
              icon: Icons.confirmation_number_outlined,
              label: 'incident_id'.tr,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    controller.incidentId.value,
                    style: const TextStyle(
                      color: AppTheme.gradientBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.copy_outlined, color: AppTheme.gradientBlue, size: 13),
                ],
              ),
            ),
            _divider(p),
            _detailRow(
              p: p,
              icon: Icons.calendar_today_outlined,
              label: 'date_time_label'.tr,
              value: controller.submittedOnText,
            ),
            _divider(p),
            _detailRow(
              p: p,
              icon: Icons.location_on_outlined,
              label: 'location_label'.tr,
              value: controller.locationCtrl.text,
            ),
            _divider(p),
            _detailRow(
              p: p,
              icon: Icons.warning_amber_rounded,
              label: 'incident_type_label'.tr,
              value: controller.selectedIncidentType.value.label,
            ),
            _divider(p),
            _detailRow(
              p: p,
              icon: Icons.speed_outlined,
              label: 'severity_label'.tr,
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: controller.severity.value.color.withValues(
                    alpha: 0.15,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: controller.severity.value.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      controller.severity.value.label,
                      style: TextStyle(
                        color: controller.severity.value.color,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider(DriverPalette p) =>
      Divider(color: p.divider, height: 1);

  Widget _detailRow({
    required DriverPalette p,
    required IconData icon,
    required String label,
    String? value,
    Widget? trailing,
    bool isLast = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 15),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: p.textMuted, fontSize: 12),
                ),
            trailing ?? Text(value ?? '—',
                  style: TextStyle(color: p.textPrimary, fontSize: 12.5,
                      fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- "What happens next?" card ----------------
  Widget _buildWhatsNextCard(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'what_happens_next'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _nextStepRow(
            p: p,
            icon: Icons.visibility_outlined,
            title: 'review_title'.tr,
            description: 'review_incident_team_desc'.tr,
          ),
          const SizedBox(height: 12),
          _nextStepRow(
            p: p,
            icon: Icons.bolt_outlined,
            title: 'action_title'.tr,
            description: 'appropriate_action_desc'.tr,
          ),
          const SizedBox(height: 12),
          _nextStepRow(
            p: p,
            icon: Icons.notifications_none_rounded,
            title: 'update_title'.tr,
            description: 'update_notified_desc'.tr,
          ),
        ],
      ),
    );
  }

  Widget _nextStepRow({
    required DriverPalette p,
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(color: p.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Footer buttons ----------------
  Widget _buildFooterButtons(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(
          top: BorderSide(color: p.divider),
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: controller.onViewIncidentsList,
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.list_alt_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'view_incidents_log'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: controller.onGoToHome,
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.gradientBlue),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.home_outlined, color: AppTheme.gradientBlue, size: 17),
                  const SizedBox(width: 8),
                  Text(
                    'go_to_home'.tr,
                    style: const TextStyle(
                      color: AppTheme.gradientBlue,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
