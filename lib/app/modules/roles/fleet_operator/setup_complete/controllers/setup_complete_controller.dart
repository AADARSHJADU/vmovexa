import 'package:get/get.dart';
import '../../../../../routes/app_routes.dart';

class SetupCompleteController extends GetxController {
  late final String fleetName;
  late final String vehicleName;
  late final String driverName;
  late final String gpsName;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    fleetName = (args is Map) ? (args['fleetName'] ?? 'city_bus_fleet_default'.tr) : 'city_bus_fleet_default'.tr;
    vehicleName = (args is Map) ? (args['vehicleName'] ?? 'sample_bus_reg_no'.tr) : 'sample_bus_reg_no'.tr;
    driverName = (args is Map) ? (args['driverName'] ?? 'sample_driver_name'.tr) : 'sample_driver_name'.tr;
    gpsName = (args is Map) ? (args['gpsName'] ?? 'GPS-TRK-00123') : 'GPS-TRK-00123';
  }

  void viewVehicleDetails() {
    Get.offAllNamed(Routes.FLEET_OP_DASHBOARD);
    Get.toNamed(Routes.VEHICLE_DETAILS, arguments: {
      'vehicleName': vehicleName,
      'fleetName': fleetName,
    });
  }

  void backToFleet() {
    Get.offAllNamed(Routes.FLEET_OP_DASHBOARD);
  }
}
