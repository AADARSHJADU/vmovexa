// lib/app/modules/roles/government/emergency_details/bindings/gov_edit_emergency_binding.dart
import 'package:get/get.dart';
import '../controllers/gov_edit_emergency_controller.dart';

class GovEditEmergencyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GovEditEmergencyController>(
      () => GovEditEmergencyController(),
    );
  }
}
