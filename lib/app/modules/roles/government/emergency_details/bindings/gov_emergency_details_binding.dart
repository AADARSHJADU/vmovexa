// lib/app/modules/roles/government/emergency_details/bindings/gov_emergency_details_binding.dart
import 'package:get/get.dart';
import '../controllers/gov_emergency_details_controller.dart';

class GovEmergencyDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GovEmergencyDetailsController>(
      () => GovEmergencyDetailsController(),
    );
  }
}
