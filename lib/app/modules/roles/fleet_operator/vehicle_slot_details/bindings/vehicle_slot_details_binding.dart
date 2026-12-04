import 'package:get/get.dart';
import '../controllers/vehicle_slot_details_controller.dart';

class VehicleSlotDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VehicleSlotDetailsController>(
      () => VehicleSlotDetailsController(),
    );
  }
}
