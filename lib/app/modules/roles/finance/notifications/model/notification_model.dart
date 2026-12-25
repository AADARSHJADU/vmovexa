import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/finance_l10n.dart';
import '../../utils/finance_palette.dart';

class FinanceNotificationModel {
  final String id;
  final String title;
  final String description;
  final String category; // 'Invoices', 'Payments', 'Subscriptions', 'System'
  final String time;
  final String dateGroup;
  final RxBool isUnread;

  FinanceNotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.time,
    required this.dateGroup,
    required bool isUnread,
  }) : isUnread = isUnread.obs;

  factory FinanceNotificationModel.fromJson(Map<String, dynamic> json) {
    final catRaw = (json['category'] ?? 'System').toString();
    String cat = 'System';
    if (catRaw.toLowerCase().contains('inv')) {
      cat = 'Invoices';
    } else if (catRaw.toLowerCase().contains('pay')) {
      cat = 'Payments';
    } else if (catRaw.toLowerCase().contains('sub')) {
      cat = 'Subscriptions';
    }

    final createdAtStr = json['created_at']?.toString() ?? json['createdAt']?.toString();
    String formattedTime = 'just_now'.tr;
    String group = 'today'.tr;

    if (createdAtStr != null && createdAtStr.isNotEmpty) {
      try {
        final dt = DateTime.parse(createdAtStr).toLocal();
        final now = DateTime.now();
        final diff = now.difference(dt);
        if (diff.inDays == 0 && now.day == dt.day) {
          group = 'today'.tr;
          formattedTime = FinanceL10n.formatClock12(dt, padHour: false);
        } else if (diff.inDays <= 1 || (now.day - dt.day == 1)) {
          group = 'yesterday'.tr;
          formattedTime = '${'yesterday'.tr}, ${FinanceL10n.formatClock12(dt, padHour: false)}';
        } else {
          group = FinanceL10n.formatDate(dt, padDay: false);
          formattedTime = group;
        }
      } catch (_) {
        formattedTime = createdAtStr;
      }
    }

    final read = json['is_read'] == true || json['read'] == true;

    return FinanceNotificationModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'notifications'.tr,
      description: json['body']?.toString() ?? json['message']?.toString() ?? json['description']?.toString() ?? '',
      category: cat,
      time: formattedTime,
      dateGroup: group,
      isUnread: !read,
    );
  }

  IconData get icon {
    switch (category) {
      case 'Invoices':
        return Icons.description_outlined;
      case 'Payments':
        return Icons.currency_exchange_outlined;
      case 'Subscriptions':
        return Icons.card_membership_outlined;
      default:
        return Icons.notifications_none_outlined;
    }
  }

  Color get iconColor {
    final p = FinPalette.current;
    switch (category) {
      case 'Invoices':
        return p.blueText;
      case 'Payments':
        return p.greenText;
      case 'Subscriptions':
        return p.purpleText;
      default:
        return p.textSecondary;
    }
  }
}
