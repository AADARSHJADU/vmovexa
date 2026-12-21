import 'package:get/get.dart';
import 'package:vmovexa/app/data/services/government_service.dart';
import '../controllers/gov_lead_details_controller.dart';

class GovLeadDetailsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<GovernmentService>()) {
      Get.put(GovernmentService());
    }
    Get.lazyPut<GovLeadDetailsController>(() => GovLeadDetailsController());
  }
}
