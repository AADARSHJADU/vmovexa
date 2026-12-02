import 'package:get/get.dart';
import '../controllers/advertiser_profile_controller.dart';

class AdvertiserProfileBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AdvertiserProfileController>()) {
      Get.put<AdvertiserProfileController>(AdvertiserProfileController());
    }
  }
}
