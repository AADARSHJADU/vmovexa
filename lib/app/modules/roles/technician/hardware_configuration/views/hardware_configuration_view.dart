import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/edge_device_model.dart';
import 'package:vmovexa/app/modules/roles/technician/hardware_configuration/views/system_settings_tab.dart';
import '../../utils/tech_palette.dart';
import '../controllers/hardware_config_controller.dart';
import 'display_settings_tab.dart';
import 'network_settings_tab.dart';

class HardwareConfigurationView extends GetView<HardwareConfigController> {
  const HardwareConfigurationView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoadingDevices.value && controller.deviceList.isEmpty) {
            return Center(
              child: CircularProgressIndicator(color: p.indigo),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  children: [
                    _buildHeader(p),
                    const SizedBox(height: 12),
                    _buildDeviceSummaryCard(p),
                    const SizedBox(height: 12),
                    _buildTabBar(p),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Obx(() {
                  if (controller.isLoadingConfig.value) {
                    return Center(
                      child: CircularProgressIndicator(color: p.indigo),
                    );
                  }

                  switch (controller.selectedTabIndex.value) {
                    case 1:
                      return const NetworkSettingsTab();
                    case 2:
                      return const SystemSettingsTab();
                    default:
                      return const DisplaySettingsTab();
                  }
                }),
              ),
              _buildFooter(p),
            ],
          );
        }),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader(TechPalette p) {
    return Obx(() {
      final dev = controller.selectedDevice.value;
      final boxId = dev?.boxId.isNotEmpty == true
          ? dev!.boxId
          : (controller.selectedDeviceId.value.isNotEmpty ? controller.selectedDeviceId.value : '—');

      return Row(
        children: [
          GestureDetector(
            onTap: controller.onBackPressed,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
                boxShadow: p.cardShadows,
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded, color: p.iconPrimary, size: 16),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'hardware_configuration'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 16.5, fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.indigoPillBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: p.indigo.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        boxId,
                        style: TextStyle(
                          color: p.indigoText,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${dev?.vehicleReg ?? (dev?.vehicleId != null ? '${'vehicle'.tr} ${dev!.vehicleId}' : '—')} · ${dev?.depotName ?? 'tech_central_depot'.tr}',
                  style: TextStyle(color: p.textMuted, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  // ---------------- Device Switcher & Live Status Strip ----------------
  Widget _buildDeviceSummaryCard(TechPalette p) {
    return Obx(() {
      final dev = controller.selectedDevice.value;
      final isOnline = dev?.isOnline ?? true;
      final status = (dev?.status ?? 'online').toLowerCase();
      final badgeColor = isOnline
          ? p.greenText
          : (status == 'warning' ? p.amberText : p.redText);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (isOnline ? p.green : p.red).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.memory_rounded,
                color: isOnline ? p.greenText : p.redText,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: controller.deviceList.length > 1
                  ? DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.selectedDeviceId.value.isNotEmpty
                            ? controller.selectedDeviceId.value
                            : controller.deviceList.first.id.toString(),
                        isExpanded: true,
                        dropdownColor: p.cardBg,
                        icon: Icon(Icons.arrow_drop_down, color: p.iconSecondary),
                        style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
                        items: controller.deviceList.map((EdgeDeviceModel d) {
                          return DropdownMenuItem<String>(
                            value: d.id.toString(),
                            child: Text(
                              '${d.boxId.isNotEmpty ? d.boxId : d.id.toString()} (${d.vehicleReg.isNotEmpty ? d.vehicleReg : 'tech_bus_numbered'.trParams({'id': '${d.vehicleId}'})})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            final match = controller.deviceList.firstWhereOrNull((d) => d.id.toString() == val);
                            if (match != null) {
                              controller.selectDevice(match);
                            }
                          }
                        },
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dev?.boxId ?? (dev?.id?.toString() ?? '—'),
                          style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${dev?.vehicleReg ?? (dev?.vehicleId != null ? '${'vehicle'.tr} ${dev!.vehicleId}' : '—')} · ${dev?.depotName ?? 'tech_central_depot'.tr}',
                          style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                        ),
                      ],
                    ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: badgeColor.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isOnline ? 'online_configurable'.tr : status.toUpperCase(),
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // ---------------- 3 Sub-tabs Navigation (Matching Admin Panel) ----------------
  Widget _buildTabBar(TechPalette p) {
    final icons = [
      Icons.tune_rounded,
      Icons.wifi_tethering_rounded,
      Icons.layers_outlined,
    ];

    return Obx(
      () => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: List.generate(controller.tabLabels.length, (index) {
            final isActive = controller.selectedTabIndex.value == index;
            final labelKey = controller.tabLabels[index];

            return Expanded(
              child: GestureDetector(
                onTap: () => controller.selectTab(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isActive ? AppTheme.primaryGradient : null,
                    color: isActive ? null : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppTheme.gradientPink.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    children: [
                      Icon(icons[index], size: 16, color: isActive ? Colors.white : p.textSubtle),
                      const SizedBox(height: 3),
                      Text(
                        labelKey.tr,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isActive ? Colors.white : p.textSubtle,
                          fontSize: 9.5,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ---------------- Footer (Back to Devices + Save Configuration) ----------------

  Widget _buildFooter(TechPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(
          top: BorderSide(color: p.divider),
        ),
      ),
      child: Row(
        children: [
          // Back Button
          Expanded(
            flex: 1,
            child: GestureDetector(
              onTap: controller.onBackPressed,
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.inputBorder),
                ),
                alignment: Alignment.center,
                child: Text(
                  'back_to_devices'.tr,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Save Configuration Button
          Expanded(
            flex: 1,
            child: Obx(
                  () => GestureDetector(
                onTap: controller.isSaving.value
                    ? null
                    : controller.onSaveConfiguration,
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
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
                  child: controller.isSaving.value
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.4,
                    ),
                  )
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'save_configuration'.tr,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
