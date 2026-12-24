import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import '../../../../../../theme/app_theme.dart';
import '../../../utils/tech_palette.dart';
import '../controller/register_device_controller.dart';

class RegistrationSuccessView extends GetView<RegisterDeviceController> {
  const RegistrationSuccessView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 24),
              _buildSuccessBadge(p),
              const SizedBox(height: 20),
              Text(
                'device_registered_success'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'register_edge_device_subtitle'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted, fontSize: 12.5),
              ),
              const SizedBox(height: 24),
              _buildDetailsCard(p),
              const SizedBox(height: 24),
              _buildPrimaryButton(p),
              const SizedBox(height: 10),
              _buildSecondaryButton(p),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Animated-looking success badge ----------------
  Widget _buildSuccessBadge(TechPalette p) {
    return SizedBox(
      width: 130,
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ..._buildDots(p),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.green.withValues(alpha: 0.12),
              border: Border.all(color: p.green, width: 2.5),
            ),
            child: Icon(Icons.check, color: p.greenText, size: 38),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDots(TechPalette p) {
    const positions = [
      Alignment(-0.75, -0.75),
      Alignment(0.85, -0.55),
      Alignment(-0.95, 0.15),
      Alignment(0.75, 0.75),
      Alignment(-0.35, 0.95),
      Alignment(0.25, -0.98),
    ];
    return positions
        .map(
          (a) => Align(
            alignment: a,
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: p.green, shape: BoxShape.circle),
            ),
          ),
        )
        .toList();
  }

  // ---------------- Details card ----------------
  Widget _buildDetailsCard(TechPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          _detailRow(
            p: p,
            icon: Icons.memory_rounded,
            label: 'box_id_label'.tr,
            value: controller.registeredDeviceId,
            trailing: Row(
              children: [
                Icon(Icons.circle, color: p.green, size: 7),
                const SizedBox(width: 5),
                Text('common.active'.tr, style: TextStyle(color: p.greenText, fontSize: 11.5, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          _divider(p),
          _detailRow(
            p: p,
            icon: Icons.router_rounded,
            label: 'device_info_section'.tr,
            value: controller.registeredDeviceTypeLabel,
          ),
          _divider(p),
          Obx(() {
            return _detailRow(
              p: p,
              icon: Icons.directions_bus_filled_outlined,
              label: 'select_vehicle_bus'.tr,
              value: controller.selectedVehicle.value.isEmpty ? '—' : controller.selectedVehicle.value,
              subValue: controller.registeredVehicleDepot,
            );
          }),
          _divider(p),
          _detailRow(
            p: p,
            icon: Icons.event_available_outlined,
            label: 'registered_on_label'.tr,
            value: controller.registeredOnText,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _divider(TechPalette p) => Divider(color: p.divider, height: 1);

  Widget _detailRow({
    required TechPalette p,
    required IconData icon,
    required String label,
    required String value,
    String? subValue,
    Widget? trailing,
    bool isLast = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: p.purplePillBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: p.purpleText, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: p.textMuted, fontSize: 11)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                ),
                if (subValue != null && subValue.isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Text(subValue, style: TextStyle(color: p.textSubtle, fontSize: 11)),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  // ---------------- Buttons ----------------
  Widget _buildPrimaryButton(TechPalette p) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => Get.offNamed(Routes.TECH_EDGE_SETUP),
          child: Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.gradientPink.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.terminal_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'edge_setup'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: controller.onGoToDisplayDevices,
          child: Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.borderStrong),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.devices_other_rounded, color: p.textBody, size: 18),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'edge_devices'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textBody, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecondaryButton(TechPalette p) {
    return GestureDetector(
      onTap: controller.onRegisterAnotherDevice,
      child: Container(
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.purple),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, color: p.purpleText, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'register_edge_device'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.purpleText, fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
