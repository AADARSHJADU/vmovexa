import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_palette.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../controllers/advertiser_notification_settings_controller.dart';

class AdvertiserNotificationSettingsView extends GetView<AdvertiserNotificationSettingsController> {
  const AdvertiserNotificationSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'notification_settings'.tr,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'manage_delivery_channels_sub'.tr,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text('done_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textSecondary, fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Divider(color: p.divider, height: 1),

            // Settings Body
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return Center(child: CircularProgressIndicator(color: p.blue));
                }

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Channels Header Card
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: p.cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: p.cardBorder, width: 1.2),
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
                                      'delivery_channels'.tr,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'instant_toggle_sub'.tr,
                                      style: TextStyle(color: p.textSecondary, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: p.bluePillBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: p.blue.withValues(alpha: 0.3)),
                              ),
                              child: Text(
                                'master_plus_5_channels'.tr,
                                style: TextStyle(
                                  color: p.blueText,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Divider(color: p.borderStrong, height: 1),
                            const SizedBox(height: 12),

                            // 1. Master Channel: All Notifications
                            _buildChannelTile(
                              p,
                              title: 'all_notifications'.tr,
                              description: 'all_notifications_desc'.tr,
                              icon: Icons.notifications_active_rounded,
                              iconColor: p.blue,
                              stateVar: controller.masterPush,
                              fieldKey: 'master_push',
                              isMaster: true,
                            ),

                            Divider(color: p.divider, height: 20),

                            // 2. Web Notifications (channel_in_app)
                            _buildChannelTile(
                              p,
                              title: 'web_notifications_title'.tr,
                              description: 'web_notifications_desc'.tr,
                              icon: Icons.language_rounded,
                              iconColor: p.cyan,
                              stateVar: controller.channelInApp,
                              fieldKey: 'channel_in_app',
                            ),

                            Divider(color: p.divider, height: 20),

                            // 3. Push Notifications (channel_push)
                            _buildChannelTile(
                              p,
                              title: 'push_notifications'.tr,
                              description: 'push_notifications_desc'.tr,
                              icon: Icons.smartphone_rounded,
                              iconColor: p.violet,
                              stateVar: controller.channelPush,
                              fieldKey: 'channel_push',
                            ),

                            Divider(color: p.divider, height: 20),

                            // 4. SMS Notifications (channel_sms)
                            _buildChannelTile(
                              p,
                              title: 'sms_notifications'.tr,
                              description: 'sms_notifications_desc'.tr,
                              icon: Icons.chat_bubble_outline_rounded,
                              iconColor: p.amber,
                              stateVar: controller.channelSms,
                              fieldKey: 'channel_sms',
                            ),

                            Divider(color: p.divider, height: 20),

                            // 5. Mail Notifications (channel_email)
                            _buildChannelTile(
                              p,
                              title: 'mail_notifications_title'.tr,
                              description: 'mail_notifications_desc'.tr,
                              icon: Icons.email_outlined,
                              iconColor: p.red,
                              stateVar: controller.channelEmail,
                              fieldKey: 'channel_email',
                            ),

                            Divider(color: p.divider, height: 20),

                            // 6. WhatsApp Notifications (channel_whatsapp)
                            _buildChannelTile(
                              p,
                              title: 'whatsapp_notifications'.tr,
                              description: 'whatsapp_notifications_desc'.tr,
                              icon: Icons.phone_android_rounded,
                              iconColor: p.green,
                              stateVar: controller.channelWhatsapp,
                              fieldKey: 'channel_whatsapp',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Info Helper
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.fieldBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.borderStrong),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline_rounded, color: p.textMuted, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'toggle_pref_note'.tr,
                                style: TextStyle(color: p.textSecondary, fontSize: 11, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildChannelTile(
    AdvertiserPalette p, {
    required String title,
    required String description,
    required IconData icon,
    required Color iconColor,
    required RxBool stateVar,
    required String fieldKey,
    bool isMaster = false,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: iconColor.withValues(alpha: 0.3)),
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
                  fontSize: isMaster ? 13.5 : 12.5,
                  fontWeight: isMaster ? FontWeight.bold : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(color: p.textSecondary, fontSize: 10.5),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Obx(() => Switch.adaptive(
              value: stateVar.value,
              activeThumbColor: const Color(0xFF2563EB),
              activeTrackColor: const Color(0xFF2563EB).withValues(alpha: 0.5),
              inactiveThumbColor: p.textMuted,
              inactiveTrackColor: p.borderStrong,
              onChanged: (_) => controller.toggleChannel(fieldKey, stateVar),
            )),
      ],
    );
  }
}
