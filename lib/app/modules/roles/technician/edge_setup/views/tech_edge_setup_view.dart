import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/tech_palette.dart';
import '../controllers/tech_edge_setup_controller.dart';

class TechEdgeSetupView extends GetView<TechEdgeSetupController> {
  const TechEdgeSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bgAlt,
      appBar: AppBar(
        backgroundColor: p.navBg,
        foregroundColor: p.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: p.iconPrimary),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'edge_setup_title'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'RK3588 • USB ADB • deploy_edge.bat',
              style: TextStyle(color: p.textSecondary, fontSize: 10, fontFamily: 'monospace'),
            ),
          ],
        ),
        actions: [
          Obx(
            () => IconButton(
              onPressed: controller.isVerifying.value ? null : () => controller.verifyHandshake(),
              icon: controller.isVerifying.value
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(color: p.indigoText, strokeWidth: 2),
                    )
                  : Icon(Icons.refresh_rounded, color: p.indigoText),
              tooltip: 'refresh_status'.tr,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSubtitleHeader(p),
              const SizedBox(height: 14),
              _buildOneCommandCard(p),
              const SizedBox(height: 14),
              _buildOfflineDownloadCard(p),
              const SizedBox(height: 16),
              _buildHandshakeMonitorCard(p),
              const SizedBox(height: 16),
              _buildDiagnosticsAccordion(context, p),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Subtitle Banner ----------------
  Widget _buildSubtitleHeader(TechPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.terminal_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'edge_setup_title'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 3),
                Text(
                  'edge_setup_subtitle'.tr,
                  style: TextStyle(color: p.textBody, fontSize: 11, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Card 1: Fully Automatic Installer Card ----------------
  Widget _buildOneCommandCard(TechPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.indigo.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: p.indigo.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tag Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: p.indigoPillBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.indigo.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield_outlined, color: p.indigoText, size: 13),
                const SizedBox(width: 5),
                Text(
                  'one_command_installer'.tr,
                  style: TextStyle(color: p.indigoText, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 4 Steps matching TechEdgeSetupPage.jsx
          _buildStepRow(p, '1', 'step_download_zip'.tr, 'step_download_zip_detail'.tr),
          const SizedBox(height: 10),
          _buildStepRow(p, '2', 'step_open_folder'.tr, 'step_open_folder_detail'.tr),
          const SizedBox(height: 10),
          _buildStepRow(p, '3', 'step_connect_usb'.tr, 'step_connect_usb_detail'.tr),
          const SizedBox(height: 10),
          _buildStepRow(p, '4', 'step_run_one_command'.tr, 'step_run_one_command_detail'.tr),
          const SizedBox(height: 16),

          // The Command Box
          Text(
            'the_command_label'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r'# Example: D:\vmovexa_core>',
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        r'.\deploy_edge.bat',
                        style: TextStyle(
                          color: p.greenText,
                          fontSize: 13.5,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => controller.copyCommand(r'.\deploy_edge.bat', 'install_command_label'.tr),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.gradientPink.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.copy_rounded, color: Colors.white, size: 14),
                        const SizedBox(width: 5),
                        Text(
                          'copy'.tr,
                          style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'command_note'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 10.5, height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _buildStepRow(TechPalette p, String number, String title, String detail) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.fieldBg.withValues(alpha: p.isDark ? 0.6 : 1.0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.borderStrong.withValues(alpha: p.isDark ? 0.45 : 1.0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: TextStyle(color: p.textSecondary, fontSize: 11, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Card 2: Offline Package Download Card ----------------
  Widget _buildOfflineDownloadCard(TechPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: p.cyanPillBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.download_rounded, color: p.cyanText, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      'step_1_download_package'.tr,
                      style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.redPillBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.red.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        'required_badge'.tr,
                        style: TextStyle(color: p.redText, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'offline_package_detail'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 10.5, height: 1.3),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: p.inputBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Text(
                    '${'example_path_label'.tr} D:\\vmovexa_core\\deploy_edge.bat',
                    style: TextStyle(color: p.textBody, fontSize: 10, fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Obx(
            () => InkWell(
              onTap: controller.isDownloading.value ? null : controller.downloadCorePackage,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: controller.isDownloading.value ? null : AppTheme.primaryGradient,
                  color: controller.isDownloading.value ? p.elevatedBg : null,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: controller.isDownloading.value
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 1.8),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.file_download_outlined, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'download_zip'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Card 3: Live Telemetry & Handshake Monitor Card ----------------
  Widget _buildHandshakeMonitorCard(TechPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Pulsing Dot
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: p.green,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: p.green, blurRadius: 6, spreadRadius: 1),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'live_handshake_monitor'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Obx(
                () => controller.lastCheckTime.value.isNotEmpty
                    ? Text(
                        controller.lastCheckTime.value,
                        style: TextStyle(color: p.textMuted, fontSize: 10.5, fontFamily: 'monospace'),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Quick Select Dropdown if devices exist
          Obx(() {
            final devList = controller.registeredDevices;
            if (devList.isEmpty) return const SizedBox.shrink();

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.borderStrong),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: (controller.targetBoxId.value == 'APC3588Q26360091' ||
                          devList.any((d) => d.boxId == controller.targetBoxId.value))
                      ? controller.targetBoxId.value
                      : null,
                  hint: Text('select_deployed_device_hint'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12)),
                  isExpanded: true,
                  dropdownColor: p.cardBg,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                  items: [
                    if (!devList.any((d) => d.boxId == 'APC3588Q26360091'))
                      DropdownMenuItem<String>(
                        value: 'APC3588Q26360091',
                        child: Text('apc3588_simulated_bus_1'.tr),
                      ),
                    ...devList.map((d) {
                      final veh = d.vehicleRegistration.isNotEmpty && d.vehicleRegistration != '—'
                          ? ' (${d.vehicleRegistration})'
                          : '';
                      return DropdownMenuItem<String>(
                        value: d.boxId,
                        child: Text('${d.boxId}$veh'),
                      );
                    }),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      controller.targetBoxId.value = val;
                      controller.boxIdTextCtrl.text = val;
                      controller.verifyHandshake(val);
                    }
                  },
                ),
              ),
            );
          }),

          // Box ID Input + Check Button
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.boxIdTextCtrl,
                  style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    hintText: 'enter_box_id_ph'.tr,
                    hintStyle: TextStyle(color: p.textMuted, fontSize: 11),
                    filled: true,
                    fillColor: p.fieldBg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: p.borderStrong),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: p.borderStrong),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: p.green),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Obx(
                () => InkWell(
                  onTap: controller.isVerifying.value ? null : () => controller.verifyHandshake(),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      gradient: controller.isVerifying.value ? null : AppTheme.primaryGradient,
                      color: controller.isVerifying.value ? p.elevatedBg : null,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.gradientPink.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: controller.isVerifying.value
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              'check_status'.tr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 4 Status Tiles
          _buildLiveTilesGrid(p),
          const SizedBox(height: 14),

          // Handshake Result Banner
          _buildHandshakeResultBanner(p),
        ],
      ),
    );
  }

  Widget _buildLiveTilesGrid(TechPalette p) {
    return Obx(() {
      final data = controller.handshakeData.value;
      final isOnline = data?['isOnline'] == true;
      final isReg = data?['isRegistered'] == true;
      final gps = data?['gps'] as Map?;
      final isGpsLocked = gps?['locked'] == true;
      final telemetry = data?['telemetry'] as Map?;

      return GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.6,
        children: [
          // Tile 1: DB Registration
          _buildStatusTile(
            p: p,
            title: 'db_registration'.tr,
            badge: isReg ? 'registered'.tr : 'pending'.tr,
            badgeBg: isReg ? p.greenPillBg : p.amberPillBg,
            badgeColor: isReg ? p.greenText : p.amberText,
            mainText: data?['boxId'] ?? controller.targetBoxId.value,
            subText: isReg ? 'verified_in_db'.tr : 'auto_reg_desc'.tr,
          ),

          // Tile 2: Broker State
          _buildStatusTile(
            p: p,
            title: 'broker_state'.tr,
            badge: isOnline ? 'online'.tr.toUpperCase() : 'offline'.tr.toUpperCase(),
            badgeBg: isOnline ? p.greenPillBg : p.redPillBg,
            badgeColor: isOnline ? p.greenText : p.redText,
            mainText: isOnline ? 'emqx_connected'.tr : 'no_heartbeat'.tr,
            subText: '${'last_seen'.tr} ${controller.lastCheckTime.value.isNotEmpty ? controller.lastCheckTime.value : "—"}',
          ),

          // Tile 3: GPS Telemetry
          _buildStatusTile(
            p: p,
            title: 'gps_fix'.tr,
            badge: isGpsLocked ? 'tech_sats_count'.trParams({'n': '${gps?['satellites'] ?? 0}'}) : 'tech_no_fix'.tr,
            badgeBg: isGpsLocked ? p.cyanPillBg : p.subtleOverlay,
            badgeColor: isGpsLocked ? p.cyanText : p.textSecondary,
            mainText: isGpsLocked ? 'tech_speed_lock'.trParams({'speed': '${gps?['speed'] ?? 0}'}) : 'awaiting_sat'.tr,
            subText: isGpsLocked ? 'tech_lat_lng_broadcasting'.tr : 'tech_no_valid_sat_lock'.tr,
          ),

          // Tile 4: HW Vitals
          _buildStatusTile(
            p: p,
            title: 'hw_vitals'.tr,
            badge: 'RK3588',
            badgeBg: p.violetPillBg,
            badgeColor: p.violetText,
            mainText: telemetry != null
                ? '${telemetry['socTemp'] ?? '—'} • ${telemetry['cpuUsage'] ?? '—'}'
                : '— • —',
            subText: telemetry != null
                ? '${'ram_label'.tr}: ${telemetry['ramUsage'] ?? '—'} • ${telemetry['connectedScreens'] ?? 0} ${'screen_label'.tr}'
                : 'tech_no_telemetry'.tr,
          ),
        ],
      );
    });
  }


  Widget _buildStatusTile({
    required TechPalette p,
    required String title,
    required String badge,
    required Color badgeBg,
    required Color badgeColor,
    required String mainText,
    required String subText,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.fieldBg.withValues(alpha: p.isDark ? 0.6 : 1.0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Text(
            mainText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subText,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 9.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }



  Widget _buildHandshakeResultBanner(TechPalette p) {
    return Obx(() {
      final isOnline = controller.handshakeData.value?['isOnline'] == true;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isOnline ? p.greenPillBg : p.fieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isOnline ? p.green.withValues(alpha: 0.4) : p.borderStrong,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              isOnline
                  ? Icons.check_circle_rounded
                  : Icons.info_outline_rounded,
              color: isOnline ? p.greenText : p.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isOnline
                        ? 'prov_verified_banner'.tr
                        : 'ready_prov_banner'.tr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                    style: TextStyle(
                      color: isOnline ? p.greenText : p.textPrimary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isOnline
                        ? 'tech_edge_box_active_banner'.trParams({'id': controller.targetBoxId.value})
                        : 'tech_run_deploy_bat_banner'.tr,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 4),

            Flexible(
              child: TextButton(
                onPressed: () => controller.verifyHandshake(),
                style: TextButton.styleFrom(
                  foregroundColor: p.indigoText,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  're_test_handshake'.tr,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }


  // ---------------- Card 4: Diagnostics Accordion ----------------
  Widget _buildDiagnosticsAccordion(BuildContext context, TechPalette p) {
    final adbCommands = [
      {'key': 'adb_cmd_usb_devices', 'cmd': 'adb devices'},
      {'key': 'adb_cmd_serial_number', 'cmd': 'adb shell getprop ro.serialno'},
      {'key': 'adb_cmd_stream_core_log', 'cmd': 'adb shell "tail -f /data/vmovexa-core/core.log"'},
      {'key': 'adb_cmd_manual_recovery', 'cmd': 'adb shell "/data/vmovexa-core/run.sh"'},
      {'key': 'adb_cmd_open_fully_kiosk', 'cmd': 'adb shell "am start --user 0 -n de.ozerov.fully/.MainActivity -a android.intent.action.VIEW -d http://127.0.0.1:8888"'},
      {'key': 'adb_cmd_reboot_box', 'cmd': 'adb reboot'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: p.iconSecondary,
          collapsedIconColor: p.textSubtle,
          title: Text(
            'diagnostics_troubleshoot'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            'diagnostics_troubleshoot_desc'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 10.5),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                children: adbCommands.map((item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.fieldBg.withValues(alpha: p.isDark ? 0.55 : 1.0),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.borderStrong),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item['key']!.tr,
                                style: TextStyle(color: p.textBody, fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ),
                            InkWell(
                              onTap: () => controller.copyCommand(item['cmd']!, item['key']!.tr),
                              child: Row(
                                children: [
                                  Icon(Icons.copy_rounded, color: p.indigoText, size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    'copy'.tr,
                                    style: TextStyle(color: p.indigoText, fontSize: 10.5, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: p.inputBg,
                            borderRadius: BorderRadius.circular(8),
                            border: p.isDark ? null : Border.all(color: p.cardBorder),
                          ),
                          child: Text(
                            item['cmd']!,
                            style: TextStyle(color: p.textSecondary, fontSize: 11, fontFamily: 'monospace'),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
