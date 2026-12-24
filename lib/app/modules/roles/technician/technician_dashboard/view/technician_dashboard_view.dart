import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/technician/profile/view/profile_view.dart';
import 'package:vmovexa/app/modules/roles/technician/utils/tech_palette.dart';
import '../../display_devices/view/display_devices_view.dart';
import '../../work_orders/views/tech_work_orders_view.dart';
import '../../home/view/home_view.dart';
import '../controller/technician_dashboard_controller.dart';
import '../widgets/technician_drawer.dart';

class TechnicianDashboardView extends GetView<TechnicianDashboardController> {
  const TechnicianDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      key: controller.scaffoldKey,
      drawer: const TechnicianDrawer(),
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          switch (controller.selectedNavIndex.value) {
            case 0:
              return const HomeView();
            case 1:
              return const TechWorkOrdersView();
            case 2:
              return DisplayDevicesView();
            // case 3:
            //   return const HardwareConfigurationView();
            case 3:
              return const ProfileView();
            default:
              return const HomeView();
          }
        }),
      ),

      // Bottom Navigation Bar (5 Items: Dashboard, Field Work Order, Edge Device, Hardware Config, Profile)
      bottomNavigationBar: Obx(
        () => Container(
          decoration: BoxDecoration(
            color: p.navBg,
            border: Border(top: BorderSide(color: p.divider, width: 1.2)),
          ),
          child: BottomNavigationBar(
            currentIndex: controller.selectedNavIndex.value,
            onTap: controller.onNavItemTapped,
            backgroundColor: p.navBg,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: p.indigoText,
            unselectedItemColor: p.textMuted,
            selectedFontSize: 10,
            unselectedFontSize: 10,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
            items: [
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'assets/icons/home.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(p.textMuted, BlendMode.srcIn),
                ),
                activeIcon: SvgPicture.asset(
                  'assets/icons/home.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(p.indigoText, BlendMode.srcIn),
                ),
                label: 'dashboard'.tr,
              ),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'assets/icons/fleet_operator_icons/fleetsManagedA2.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(p.textMuted, BlendMode.srcIn),
                ),
                activeIcon: SvgPicture.asset(
                  'assets/icons/fleet_operator_icons/fleetsManagedA2.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(p.indigoText, BlendMode.srcIn),
                ),
                label: 'field_orders'.tr,
              ),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'assets/icons/tv.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(p.textMuted, BlendMode.srcIn),
                ),
                activeIcon: SvgPicture.asset(
                  'assets/icons/tv.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(p.indigoText, BlendMode.srcIn),
                ),
                label: 'edge_devices'.tr,
              ),
              BottomNavigationBarItem(
                icon: SvgPicture.asset(
                  'assets/icons/profile.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(p.textMuted, BlendMode.srcIn),
                ),
                activeIcon: SvgPicture.asset(
                  'assets/icons/profile.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(p.indigoText, BlendMode.srcIn),
                ),
                label: 'profile'.tr,
              ),
              // BottomNavigationBarItem(
              //   icon: SvgPicture.asset(
              //     'assets/icons/fleet_operator_icons/profileHeaderSettingA.svg',
              //     width: 20,
              //     height: 20,
              //     colorFilter: const ColorFilter.mode(AppColors.textMuted, BlendMode.srcIn),
              //   ),
              //   activeIcon: SvgPicture.asset(
              //     'assets/icons/fleet_operator_icons/profileHeaderSettingA.svg',
              //     width: 20,
              //     height: 20,
              //     colorFilter: const ColorFilter.mode(Color(0xFF818CF8), BlendMode.srcIn),
              //   ),
              //   label: 'hardware_config'.tr,
              // ),

            ],
          ),
        ),
      ),
    );
  }
}
