import 'package:get/get.dart';
import '../controllers/advertiser_lead_details_controller.dart';

class AdvertiserLeadDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdvertiserLeadDetailsController>(() => AdvertiserLeadDetailsController());
  }
}
