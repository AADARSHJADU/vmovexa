import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../controllers/notification_settings_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../auth/login/controllers/login_controller.dart';

class NotificationSettingsView extends StatelessWidget {
  const NotificationSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<NotificationSettingsController>()
        ? Get.find<NotificationSettingsController>()
        : Get.put(NotificationSettingsController());

    return Scaffold(
      backgroundColor: AppColors.background,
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
                      'notification_settings'.tr,
                      style: const TextStyle(
                        color: Colors.white,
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
                    icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 20),
                    onPressed: controller.loadSettings,
                    tooltip: 'refresh_settings'.tr,
                  ),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.loadSettings,
                color: const Color(0xFF6366F1),
                backgroundColor: const Color(0xFF1E293B),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'notification_settings_sub'.tr,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                      const SizedBox(height: 20),

                      // Main Push switch card
                      _buildPushConfigCard(controller),
                      const SizedBox(height: 24),

                      // 5 Notification Delivery Channels Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'delivery_channels'.tr,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0x263B82F6),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0x4D3B82F6)),
                            ),
                            child: Text(
                              'five_channels'.tr,
                              style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildChannelsCard(controller),
                      const SizedBox(height: 24),

                     /* // Alert Preferences Section
                      Text(
                        'alert_preferences'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _buildAlertPreferencesCard(controller),
                      const SizedBox(height: 36),*/

                      // Save Button (manual override)
                      Obx(
                        () => Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ElevatedButton(
                            onPressed: controller.isSaving.value ? null : controller.savePreferences,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: controller.isSaving.value
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SvgPicture.asset(
                                        "assets/icons/fleet_operator_icons/saveChangesA.svg",
                                        colorFilter: const ColorFilter.mode(CupertinoColors.white, BlendMode.srcIn),
                                        width: 18,
                                        height: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'save_all_preferences'.tr,
                                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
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

  Widget _buildPushConfigCard(NotificationSettingsController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Row(
        children: [
          SvgPicture.asset("assets/icons/fleet_operator_icons/notificationSettingA.svg", width: 25, height: 25),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'push_notifications'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'receive_instant_alerts_desc'.tr,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          Obx(
            () => SizedBox(
              width: 40,
              height: 30,
              child: Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: controller.pushNotifications.value,
                  onChanged: (val) => controller.togglePreference('channel_push', controller.pushNotifications, val),
                  activeThumbColor: CupertinoColors.white,
                  activeTrackColor: const Color(0xFF0051F4),
                  inactiveThumbColor: AppColors.textMuted,
                  inactiveTrackColor: AppColors.cardBorder,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelsCard(NotificationSettingsController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          _buildChannelToggleRow(
            title: 'in_app_notifications'.tr,
            subtitle: 'in_app_notifications_desc'.tr,
            state: controller.inAppNotifications,
            statusLabel: controller.inAppChannelStatus,
            fieldKey: 'channel_in_app',
            controller: controller,
            icon: "assets/icons/fleet_operator_icons/notificationSettingA.svg",
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          _buildChannelToggleRow(
            title: 'push_notifications'.tr,
            subtitle: 'push_notifications_desc'.tr,
            state: controller.pushNotifications,
            statusLabel: controller.pushChannelStatus,
            fieldKey: 'channel_push',
            controller: controller,
            icon: "assets/icons/fleet_operator_icons/pushNotificationA.svg",
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          _buildChannelToggleRow(
            title: 'email_notifications'.tr,
            subtitle: 'email_notifications_desc'.tr,
            state: controller.emailNotifications,
            statusLabel: controller.emailChannelStatus,
            fieldKey: 'channel_email',
            controller: controller,
            icon: "assets/icons/fleet_operator_icons/emailA.svg",
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          _buildChannelToggleRow(
            title: 'sms_notifications'.tr,
            subtitle: 'sms_notifications_desc'.tr,
            state: controller.smsNotifications,
            statusLabel: controller.smsChannelStatus,
            fieldKey: 'channel_sms',
            controller: controller,
            icon: "assets/icons/fleet_operator_icons/smsNotificationA.svg",
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          _buildChannelToggleRow(
            title: 'whatsapp_notifications'.tr,
            subtitle: 'whatsapp_notifications_desc'.tr,
            state: controller.whatsappNotifications,
            statusLabel: controller.whatsappChannelStatus,
            fieldKey: 'channel_whatsapp',
            controller: controller,
            icon: "assets/icons/fleet_operator_icons/whatsappA.svg",
          ),
        ],
      ),
    );
  }


  Widget _buildChannelToggleRow({
    required String title,
    required String subtitle,
    required RxBool state,
    required RxString statusLabel,
    required String fieldKey,
    required NotificationSettingsController controller,
    required String icon,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Channel Icon
        SvgPicture.asset(
          icon,
          width: 22,
          height: 22,
        ),

        const SizedBox(width: 12),

        // Title, Status and Subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Title
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(width: 6),

                  // Enabled / Disabled Status
                  Obx(
                        () => Flexible(
                      child: Text(
                        '(${state.value ? 'status_enabled'.tr : 'status_disabled'.tr})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: TextStyle(
                          color: state.value
                              ? const Color(0xFF10B981)
                              : AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 2),

              // Subtitle
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        // Notification Switch
        Obx(
              () => SizedBox(
            width: 40,
            height: 30,
            child: Transform.scale(
              scale: 0.75,
              child: Switch(
                value: state.value,
                onChanged: (val) {
                  controller.togglePreference(
                    fieldKey,
                    state,
                    val,
                  );
                },
                activeThumbColor: Colors.white,
                activeTrackColor: const Color(0xFF0051F4),
                inactiveThumbColor: AppColors.textMuted,
                inactiveTrackColor: AppColors.cardBorder,
                materialTapTargetSize:
                MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildAlertPreferencesCard(NotificationSettingsController controller) {
    final isAdvertiser = LoginController.currentRole == 'Advertisement';

    if (isAdvertiser) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          children: [
            _buildSwitchRow(
              'campaign_updates'.tr,
              'campaign_updates_desc'.tr,
              controller.vehicleAlerts,
              'alert_vehicle',
              controller,
              "assets/icons/fleet_operator_icons/fleetsManagedA2.svg",
            ),
            const Divider(color: AppColors.cardBorder, height: 20),
            _buildSwitchRow(
              'payment_notifications'.tr,
              'payment_notifications_desc'.tr,
              controller.tripUpdates,
              'alert_trips',
              controller,
              "assets/icons/fleet_operator_icons/locationA.svg",
            ),
            const Divider(color: AppColors.cardBorder, height: 20),
            _buildSwitchRow(
              'system_updates'.tr,
              'system_updates_desc'.tr,
              controller.maintenanceReminders,
              'alert_maintenance',
              controller,
              "assets/icons/fleet_operator_icons/maintainceReminderA.svg",
            ),
            const Divider(color: AppColors.cardBorder, height: 20),
            _buildSwitchRow(
              'security_alerts'.tr,
              'security_alerts_adv_desc'.tr,
              controller.securityAlerts,
              'alert_security',
              controller,
              "assets/icons/fleet_operator_icons/securityA.svg",
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          _buildSwitchRow(
            'vehicle_alerts'.tr,
            'vehicle_alerts_desc'.tr,
            controller.vehicleAlerts,
            'alert_vehicle',
            controller,
            "assets/icons/fleet_operator_icons/fleetsManagedA2.svg",
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          _buildSwitchRow(
            'trip_updates'.tr,
            'trip_updates_desc'.tr,
            controller.tripUpdates,
            'alert_trips',
            controller,
            "assets/icons/fleet_operator_icons/locationA.svg",
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          _buildSwitchRow(
            'maintenance_reminders'.tr,
            'maintenance_reminders_desc'.tr,
            controller.maintenanceReminders,
            'alert_maintenance',
            controller,
            "assets/icons/fleet_operator_icons/maintainceReminderA.svg",
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          _buildSwitchRow(
            'system_notifications'.tr,
            'system_notifications_desc'.tr,
            controller.systemNotifications,
            'alert_system',
            controller,
            "assets/icons/fleet_operator_icons/notificationSettingA.svg",
          ),
          const Divider(color: AppColors.cardBorder, height: 20),
          _buildSwitchRow(
            'security_alerts'.tr,
            'security_alerts_desc'.tr,
            controller.securityAlerts,
            'alert_security',
            controller,
            "assets/icons/fleet_operator_icons/securityA.svg",
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchRow(
    String title,
    String subtitle,
    RxBool state,
    String fieldKey,
    NotificationSettingsController controller,
    String icon,
  ) {
    return Row(
      children: [
        SvgPicture.asset(icon, width: 22, height: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
              ),
            ],
          ),
        ),
        Obx(
          () => SizedBox(
            width: 40,
            height: 30,
            child: Transform.scale(
              scale: 0.75,
              child: Switch(
                value: state.value,
                onChanged: (val) => controller.togglePreference(fieldKey, state, val),
                activeThumbColor: Colors.white,
                activeTrackColor: const Color(0xFF0051F4),
                inactiveThumbColor: AppColors.textMuted,
                inactiveTrackColor: AppColors.cardBorder,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
