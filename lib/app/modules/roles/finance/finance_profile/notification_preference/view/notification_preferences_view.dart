import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../../utils/finance_palette.dart';
import '../controller/notification_preferences_controller.dart';

class NotificationPreferencesView extends GetView<NotificationPreferencesController> {
  const NotificationPreferencesView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    if (!Get.isRegistered<NotificationPreferencesController>()) {
      Get.put(NotificationPreferencesController());
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildHeader(p),
            ),
            Expanded(
              child: Obx(
                () => controller.isLoading.value
                    ? Center(child: CircularProgressIndicator(color: p.purple))
                    : RefreshIndicator(
                        color: p.purple,
                        backgroundColor: p.cardBg,
                        onRefresh: controller.onRefresh,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                          children: [
                            _buildChannelsCard(p),
                            const SizedBox(height: 32),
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

  // 1. Header (Breadcrumb, Title, Subtitle, Done Button)
  Widget _buildHeader(FinPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: controller.onBackPressed,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                  boxShadow: p.cardShadows,
                ),
                child: Icon(Icons.arrow_back, color: p.iconPrimary, size: 18),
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
                          'finance_portal_breadcrumb'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textSecondary, fontSize: 11),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          'notification_settings'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.indigoText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'finance_notification_settings_title'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: controller.onBackPressed,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'done_btn'.tr,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'manage_delivery_channels_sub'.tr,
          style: TextStyle(color: p.textFaint, fontSize: 11.5),
        ),
      ],
    );
  }

  // 2. 5 Master Delivery Channels Card (Admin Panel Replica)
  Widget _buildChannelsCard(FinPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'notification_delivery_channels_header'.tr,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'toggle_channels_preference'.tr,
                    style: TextStyle(color: p.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 1. Web / In-App Notifications
          Obx(
            () => _buildChannelTile(
              p,
              id: 'channel_in_app',
              title: 'pref_channel_web_title'.tr,
              desc: 'pref_channel_web_desc'.tr,
              icon: Icons.language,
              iconColor: p.blueText,
              enabled: controller.channelInApp.value,
              onToggle: (val) => controller.toggleChannel('channel_in_app', controller.channelInApp.value),
            ),
          ),
          const SizedBox(height: 10),

          // 2. Push Notifications
          Obx(
            () => _buildChannelTile(
              p,
              id: 'channel_push',
              title: 'pref_channel_push_title'.tr,
              desc: 'pref_channel_push_desc'.tr,
              icon: Icons.phone_android,
              iconColor: p.indigoText,
              enabled: controller.channelPush.value,
              onToggle: (val) => controller.toggleChannel('channel_push', controller.channelPush.value),
            ),
          ),
          const SizedBox(height: 10),

          // 3. SMS Notifications
          Obx(
            () => _buildChannelTile(
              p,
              id: 'channel_sms',
              title: 'pref_channel_sms_title'.tr,
              desc: 'pref_channel_sms_desc'.tr,
              icon: Icons.chat_bubble_outline,
              iconColor: p.amberText,
              enabled: controller.channelSms.value,
              onToggle: (val) => controller.toggleChannel('channel_sms', controller.channelSms.value),
            ),
          ),
          const SizedBox(height: 10),

          // 4. Mail Notifications
          Obx(
            () => _buildChannelTile(
              p,
              id: 'channel_email',
              title: 'pref_channel_mail_title'.tr,
              desc: 'pref_channel_mail_desc'.tr,
              icon: Icons.mail_outline,
              iconColor: p.redText,
              enabled: controller.channelEmail.value,
              onToggle: (val) => controller.toggleChannel('channel_email', controller.channelEmail.value),
            ),
          ),
          const SizedBox(height: 10),

          // 5. WhatsApp Notifications
          Obx(
            () => _buildChannelTile(
              p,
              id: 'channel_whatsapp',
              title: 'pref_channel_whatsapp_title'.tr,
              desc: 'pref_channel_whatsapp_desc'.tr,
              icon: Icons.verified_user_outlined,
              iconColor: p.greenText,
              enabled: controller.channelWhatsapp.value,
              onToggle: (val) => controller.toggleChannel('channel_whatsapp', controller.channelWhatsapp.value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChannelTile(
    FinPalette p, {
    required String id,
    required String title,
    required String desc,
    required IconData icon,
    required Color iconColor,
    required bool enabled,
    required ValueChanged<bool> onToggle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: enabled,
            onChanged: onToggle,
            activeTrackColor: p.green,
            activeThumbColor: Colors.white,
            inactiveTrackColor: p.badgeNeutralBg,
            inactiveThumbColor: p.textSecondary,
          ),
        ],
      ),
    );
  }
}
