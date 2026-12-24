import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/edge_device_model.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/tech_palette.dart';
import '../../utils/technician_l10n.dart';
import '../controller/display_devices_controller.dart';

class DisplayDevicesView extends GetView<DisplayDevicesController> {
  const DisplayDevicesView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;

    // Ensure controller is registered before accessing GetView.controller
    if (!Get.isRegistered<DisplayDevicesController>()) {
      Get.put<DisplayDevicesController>(
        DisplayDevicesController(),
      );
    }

    return Scaffold(
      backgroundColor: p.bgAlt,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildHeader(context, p),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.allDevices.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: p.indigo,
                    ),
                  );
                }

                return RefreshIndicator(
                  color: p.indigo,
                  backgroundColor: p.cardBg,
                  onRefresh: controller.onRefresh,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      const SizedBox(height: 6),
                      _buildStatsGrid(p),
                      const SizedBox(height: 16),
                      _buildSearchBar(p),
                      const SizedBox(height: 12),
                      _buildFilterTabs(p),
                      const SizedBox(height: 14),
                      _buildSectionTitle(context, p),
                      const SizedBox(height: 10),
                      _buildDeviceList(context, p),
                      const SizedBox(height: 16),
                      if (controller.filteredDevices.isNotEmpty)
                        _buildPaginationFooter(p),
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }


  // ---------------- Header with Edge Setup & Refresh ----------------
  Widget _buildHeader(BuildContext context, TechPalette p) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left Side: Title + Description
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      'edge_devices'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: p.indigoPillBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: p.indigo.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Obx(
                            () => Text(
                          '${controller.allDevices.length} ${'tech_units_caps'.tr}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.indigoText,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                'tech_display_devices_sub'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 6),

        // Edge Setup Button
        InkWell(
          onTap: controller.goToEdgeSetup,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.gradientPink.withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.terminal_rounded,
                  color: Colors.white,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  'edge_setup'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 4),

        // Refresh Button
        IconButton(
          onPressed: controller.onRefresh,
          icon: Icon(
            Icons.refresh_rounded,
            color: p.iconSecondary,
            size: 18,
          ),
          constraints: const BoxConstraints(
            minWidth: 36,
            minHeight: 36,
          ),
          padding: const EdgeInsets.all(8),
          style: IconButton.styleFrom(
            backgroundColor: p.fieldBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- 4 KPI Stat Cards (Matching Admin Panel) ----------------
  Widget _buildStatsGrid(TechPalette p) {
    return Obx(() {
      return GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.1,
        children: [
          _buildStatCard(
            p: p,
            title: 'total_units_caps'.tr,
            count: controller.totalDevices.toString(),
            color: p.indigoText,
            icon: Icons.memory_rounded,
          ),
          _buildStatCard(
            p: p,
            title: 'online_units_caps'.tr,
            count: controller.onlineCount.toString(),
            color: p.greenText,
            icon: Icons.check_circle_rounded,
          ),
          _buildStatCard(
            p: p,
            title: 'active_units_caps'.tr,
            count: controller.activeCount.toString(),
            color: p.cyanText,
            icon: Icons.power_rounded,
          ),
          _buildStatCard(
            p: p,
            title: 'offline_units_caps'.tr,
            count: controller.offlineCount.toString(),
            color: p.redText,
            icon: Icons.signal_cellular_connected_no_internet_4_bar_rounded,
          ),
        ],
      );
    });
  }

  Widget _buildStatCard({
    required TechPalette p,
    required String title,
    required String count,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    count,
                    style: TextStyle(
                      color: color,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
        ],
      ),
    );
  }

  // ---------------- Search Bar ----------------
  Widget _buildSearchBar(TechPalette p) {
    return TextField(
      onChanged: controller.onSearchChanged,
      style: TextStyle(color: p.textPrimary, fontSize: 13),
      decoration: InputDecoration(
        hintText: 'search_devices_hint'.tr,
        hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
        prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 20),
        filled: true,
        fillColor: p.fieldBg,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: p.isDark ? BorderSide.none : BorderSide(color: p.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: p.isDark ? BorderSide.none : BorderSide(color: p.inputBorder),
        ),
      ),
    );
  }

  // ---------------- Filter Tabs ('All', 'Online', 'Offline', 'Active', 'Inactive') ----------------
  Widget _buildFilterTabs(TechPalette p) {
    return Obx(() {
      final current = controller.activeTab.value;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildTabChip(p, 'All', controller.totalDevices, current == 'All'),
            const SizedBox(width: 8),
            _buildTabChip(p, 'Online', controller.onlineCount, current == 'Online'),
            const SizedBox(width: 8),
            _buildTabChip(p, 'Offline', controller.offlineCount, current == 'Offline'),
            const SizedBox(width: 8),
            _buildTabChip(p, 'Active', controller.activeCount, current == 'Active'),
            const SizedBox(width: 8),
            _buildTabChip(p, 'Inactive', controller.inactiveCount, current == 'Inactive'),
          ],
        ),
      );
    });
  }

  Widget _buildTabChip(TechPalette p, String label, int count, bool isSelected) {
    return GestureDetector(
      onTap: () => controller.setActiveTab(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : p.fieldBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.transparent : p.borderStrong,
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.gradientPink.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              TechnicianL10n.displayFilterTab(label),
              style: TextStyle(
                color: isSelected ? Colors.white : p.textMuted,
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withValues(alpha: 0.25) : p.elevatedBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  color: isSelected ? Colors.white : p.textPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Section Title + Add Device Button ----------------
  Widget _buildSectionTitle(BuildContext context, TechPalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Obx(
            () => Text(
              '${'deployed_devices_caps'.tr} (${controller.filteredDevices.length})',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppTheme.gradientPink.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ElevatedButton.icon(
            onPressed: controller.onRegisterNewDevice,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(
              'add_edge_device'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Device List ----------------
  Widget _buildDeviceList(BuildContext context, TechPalette p) {
    return Obx(() {
      final devices = controller.pagedDevices;
      if (devices.isEmpty) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 40),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            children: [
              Icon(Icons.devices_other_rounded, color: p.textFaint, size: 44),
              const SizedBox(height: 12),
              Text(
                'no_edge_devices_found'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'try_adjusting_search'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 11),
              ),
            ],
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: devices.length,
        separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
        itemBuilder: (ctx, idx) => _buildDeviceCard(ctx, p, devices[idx]),
      );
    });
  }

  // ---------------- Single Edge Device Card (Matching TechDevicesPage.jsx) ----------------
  Widget _buildDeviceCard(BuildContext context, TechPalette p, EdgeDeviceModel device) {
    final isOnline = device.isOnline;
    final isActive = device.isActive;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Box ID, Status Badge, Active Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: p.indigoPillBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.indigo.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    device.boxId,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.indigoText,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  // Status badge (online/offline)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isOnline ? p.greenPillBg : p.redPillBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isOnline
                            ? p.green.withValues(alpha: 0.3)
                            : p.red.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isOnline ? p.greenText : p.redText,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          device.status.toUpperCase(),
                          style: TextStyle(
                            color: isOnline ? p.greenText : p.redText,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Active/Inactive Toggle Button
                  GestureDetector(
                    onTap: () => controller.toggleDeviceActive(device),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isActive ? p.cyanPillBg : p.subtleOverlay,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isActive ? p.cyan.withValues(alpha: 0.4) : p.subtleBorder,
                        ),
                      ),
                      child: Text(
                        isActive ? 'active'.tr : 'inactive'.tr,
                        style: TextStyle(
                          color: isActive ? p.cyanText : p.textMuted,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Device Name & MAC
          Text(
            device.name.isNotEmpty ? device.name : device.boxId,
            style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            '${'tech_mac_prefix'.tr}: ${device.mac.isNotEmpty ? device.mac : "—"}',
            style: TextStyle(color: p.textMuted, fontSize: 10.5, fontFamily: 'monospace'),
          ),

          const SizedBox(height: 10),

          // Details Matrix Panel
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                _buildInfoRow(p, 'assigned_bus'.tr, device.vehicleRegistration, Icons.directions_bus_rounded),
                const SizedBox(height: 6),
                _buildInfoRow(p, 'sim_network'.tr, device.simNetwork, Icons.signal_cellular_alt_rounded),
                const SizedBox(height: 6),
                _buildInfoRow(p, 'agent_version'.tr, device.agentVersion, Icons.code_rounded),
                const SizedBox(height: 6),
                _buildInfoRow(p, 'depot'.tr, device.depotName, Icons.location_on_outlined),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Action Buttons: Configure Hardware, Export Logs, & 3-dot Action Menu (matching Admin Panel)
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => controller.configureHardware(device),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.fieldBg,
                    foregroundColor: p.indigoText,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.settings_outlined, size: 14),
                  label: Text(
                    'configure_hardware'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // View Details (Eye) Button
              IconButton(
                onPressed: () => controller.goToDeviceDetails(device),
                tooltip: 'view_details'.tr,
                icon: Icon(Icons.visibility_outlined, color: p.blueText, size: 18),
                constraints: const BoxConstraints(),
                style: IconButton.styleFrom(
                  backgroundColor: p.fieldBg,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.all(8),
                ),
              ),
              const SizedBox(width: 8),

              // Quick Export Logs Button
              Obx(() {
                final isExporting = controller.exportingDeviceId.value == device.idStr;
                return IconButton(
                  onPressed: controller.exportingDeviceId.value != null
                      ? null
                      : () => controller.exportDeviceReport(device),
                  tooltip: 'export_logs_btn'.tr,
                  icon: isExporting
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: p.greenText,
                          ),
                        )
                      : Icon(Icons.download_rounded, color: p.greenText, size: 18),
                  constraints: const BoxConstraints(),
                  style: IconButton.styleFrom(
                    backgroundColor: p.fieldBg,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.all(8),
                  ),
                );
              }),
              const SizedBox(width: 8),

              // 3-dot Actions Menu (matching Admin Panel EdgeDevicesPage dropdown)
              Container(
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: PopupMenuButton<String>(
                  tooltip: 'more_actions_label'.tr,
                  color: p.cardBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: p.borderStrong),
                  ),
                  icon: Icon(Icons.more_vert_rounded, color: p.iconSecondary, size: 18),
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                  onSelected: (action) {
                    switch (action) {
                      case 'details':
                        controller.goToDeviceDetails(device);
                        break;
                      case 'export':
                        controller.exportDeviceReport(device);
                        break;
                      case 'edit':
                        controller.goToEditDevice(device);
                        break;
                      case 'reboot':
                        controller.rebootDevice(context, device);
                        break;
                      case 'toggle':
                        controller.toggleDeviceActive(device);
                        break;
                      case 'delete':
                        controller.deleteDevice(context, device);
                        break;
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem<String>(
                      value: 'details',
                      child: Row(
                        children: [
                          Icon(Icons.visibility_outlined, color: p.blueText, size: 17),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'view_details'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'export',
                      child: Row(
                        children: [
                          Icon(Icons.download_rounded, color: p.greenText, size: 17),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'export_logs_btn'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, color: p.indigoText, size: 17),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'edit_edge_device'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'reboot',
                      child: Row(
                        children: [
                          Icon(Icons.restart_alt_rounded, color: p.cyanText, size: 17),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'reboot_edge_device'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'toggle',
                      child: Row(
                        children: [
                          Icon(Icons.power_settings_new_rounded, color: p.amberText, size: 17),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isActive ? 'deactivate_device'.tr : 'activate_device'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, color: p.redText, size: 17),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'delete_edge_device'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.redText, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(TechPalette p, String label, String value, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 1,
          child: Row(
            children: [
              Icon(icon, color: p.textMuted, size: 13),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textMuted, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 1,
          child: Text(
            value.isNotEmpty ? value : '—',
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  // ---------------- Pagination Footer ----------------
  Widget _buildPaginationFooter(TechPalette p) {
    return Obx(() {
      final current = controller.currentPage.value;
      final total = controller.totalPages;

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '${'showing_count'.tr} ${controller.showingFrom}–${controller.showingTo} ${'of_count'.tr} ${controller.filteredDevices.length}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textMuted, fontSize: 11),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              IconButton(
                onPressed: current > 1 ? controller.previousPage : null,
                icon: const Icon(Icons.chevron_left_rounded, size: 18),
                color: p.textPrimary,
                disabledColor: p.textFaint,
                constraints: const BoxConstraints(),
                style: IconButton.styleFrom(
                  backgroundColor: p.fieldBg,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.all(6),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$current / $total',
                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: current < total ? controller.nextPage : null,
                icon: const Icon(Icons.chevron_right_rounded, size: 18),
                color: p.textPrimary,
                disabledColor: p.textFaint,
                constraints: const BoxConstraints(),
                style: IconButton.styleFrom(
                  backgroundColor: p.fieldBg,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.all(6),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}
