import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_l10n_helper.dart';
import '../../../../auth/login/controllers/login_controller.dart';


class SupportTicket {
  final String id;
  final String title;
  final String subtitle;
  final String date;
  final String status; // 'Open', 'Resolved', 'Closed'
  final String icon;
  final Color iconColor;

  SupportTicket({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.status,
    required this.icon,
    required this.iconColor,
  });
}

class SupportHistoryController extends GetxController {
  final searchController = TextEditingController();
  final RxString activeFilter = 'All'.obs;

  final List<SupportTicket> allTickets = [
    SupportTicket(
      id: 'TKT-2026-0518-0012',
      title: 'tkt_fleet_1_title'.tr,
      subtitle: 'tkt_vehicle_id_fmt'.trParams({'id': 'VH-1024'}),
      date: FleetL10n.formatDateTime(DateTime(2026, 5, 20, 10, 30)),
      status: 'Open',
      icon:"assets/icons/fleet_operator_icons/truck.svg",
      iconColor: const Color(0xFF3B82F6),
    ),
    SupportTicket(
      id: 'TKT-2026-0512-0009',
      title: 'tkt_fleet_2_title'.tr,
      subtitle: 'tkt_vehicle_id_fmt'.trParams({'id': 'VH-1003'}),
      date: FleetL10n.formatDateTime(DateTime(2026, 5, 12, 9, 15)),
      status: 'Resolved',
      icon: "assets/icons/fleet_operator_icons/yoursupportHistoryA.svg",
      iconColor: const Color(0xFF8B5CF6),
    ),
    SupportTicket(
      id: 'TKT-2026-0505-0007',
      title: 'tkt_fleet_3_title'.tr,
      subtitle: 'tkt_vehicle_id_fmt'.trParams({'id': 'VH-0987'}),
      date: FleetL10n.formatDateTime(DateTime(2026, 5, 5, 16, 45)),
      status: 'Closed',
      icon: "assets/icons/fleet_operator_icons/pumpA.svg",
      iconColor: Colors.orangeAccent,
    ),
    SupportTicket(
      id: 'TKT-2026-0428-0005',
      title: 'tkt_fleet_4_title'.tr,
      subtitle: 'tkt_vehicle_id_fmt'.trParams({'id': 'VH-0976'}),
      date: FleetL10n.formatDateTime(DateTime(2026, 4, 28, 11, 20)),
      status: 'Resolved',
      icon: "assets/icons/profile.svg",
      iconColor: const Color(0xFF10B981),
    ),
    SupportTicket(
      id: 'TKT-2026-0415-0003',
      title: 'tkt_fleet_5_title'.tr,
      subtitle: 'tkt_app_client_warning_log'.tr,
      date: FleetL10n.formatDateTime(DateTime(2026, 4, 15, 14, 10)),
      status: 'Closed',
      icon: "assets/icons/fleet_operator_icons/securityA.svg",
      iconColor: Colors.redAccent,
    ),
  ];

  final RxList<SupportTicket> filteredTickets = <SupportTicket>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (LoginController.currentRole == 'Advertisement') {
      allTickets.clear();
      allTickets.addAll([
        SupportTicket(
          id: 'CMP-2026-000124',
          title: 'tkt_adv_1_title'.tr,
          subtitle: 'tkt_campaign_id_fmt'.trParams({'id': 'CMP-2026-000124'}),
          date: FleetL10n.formatDateTime(DateTime(2026, 5, 8, 11, 30)),
          status: 'Open',
          icon:"assets/icons/fleet_operator_icons/truck.svg",
          iconColor: const Color(0xFF8B5CF6),
        ),
        SupportTicket(
          id: 'CMP-2026-000089',
          title: 'tkt_adv_2_title'.tr,
          subtitle: 'tkt_campaign_id_fmt'.trParams({'id': 'CMP-2026-000089'}),
          date: FleetL10n.formatDateTime(DateTime(2026, 5, 6, 16, 20)),
          status: 'Resolved',
          icon: "assets/icons/fleet_operator_icons/truck.svg",
          iconColor: const Color(0xFF3B82F6),
        ),
        SupportTicket(
          id: 'CMP-2026-000067',
          title: 'tkt_adv_3_title'.tr,
          subtitle: 'tkt_campaign_id_fmt'.trParams({'id': 'CMP-2026-000067'}),
          date: FleetL10n.formatDateTime(DateTime(2026, 5, 3, 9, 15)),
          status: 'Closed',
          icon:"assets/icons/fleet_operator_icons/truck.svg",
          iconColor: Colors.orangeAccent,
        ),
      ]);
    }
    filteredTickets.assignAll(allTickets);
    ever(activeFilter, (_) => _filterTickets());
    searchController.addListener(_filterTickets);
  }


  void _filterTickets() {
    String query = searchController.text.toLowerCase();
    String filter = activeFilter.value;

    List<SupportTicket> temp = allTickets;
    if (filter != 'All') {
      temp = temp.where((t) => t.status == filter).toList();
    }
    if (query.isNotEmpty) {
      temp = temp.where((t) => t.id.toLowerCase().contains(query) || t.title.toLowerCase().contains(query)).toList();
    }
    filteredTickets.assignAll(temp);
  }

  void filterTicketsByStatus(String status) {
    activeFilter.value = status;
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
