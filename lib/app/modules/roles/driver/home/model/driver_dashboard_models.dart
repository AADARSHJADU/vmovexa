import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/driver_colors.dart';

enum ScheduleStatus { upcoming, pending, completed, inProgress }

extension ScheduleStatusX on ScheduleStatus {
  String get label {
    switch (this) {
      case ScheduleStatus.upcoming:
        return 'upcoming'.tr;
      case ScheduleStatus.pending:
        return 'pending'.tr;
      case ScheduleStatus.completed:
        return 'completed'.tr;
      case ScheduleStatus.inProgress:
        return 'in_progress'.tr;
    }
  }

  Color get color {
    switch (this) {
      case ScheduleStatus.upcoming:
        return DriverPalette.current.green;
      case ScheduleStatus.pending:
        return DriverPalette.current.textSubtle;
      case ScheduleStatus.completed:
        return const Color(0xFF3F7BF5);
      case ScheduleStatus.inProgress:
        return const Color(0xFF1C68FD);
    }
  }
}

class ScheduleEntry {
  final String time;
  final String routeName;
  final String routeDescription;
  final ScheduleStatus status;

  ScheduleEntry({
    required this.time,
    required this.routeName,
    required this.routeDescription,
    required this.status,
  });
}

class OperationalNotification {
  final String id;
  final String message;
  final String subMessage;
  final String timeAgo;
  final String icon;
  final bool isUnread;

  OperationalNotification({
    required this.id,
    required this.message,
    required this.subMessage,
    required this.timeAgo,
    required this.icon,
    this.isUnread = true,
  });
}

class DriverQuickAction {
  final String title;
  final String? subtitle;
  final String icon;
  final Color color;
  final String? route;
  final int? tabIndex;
  final bool requiresVerification;
  final int? badgeCount;

  DriverQuickAction({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    this.route,
    this.tabIndex,
    this.requiresVerification = false,
    this.badgeCount,
  });
}
