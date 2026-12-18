import 'package:get/get.dart';
import '../controllers/advertiser_leads_controller.dart';

class AdvertiserLeadsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdvertiserLeadsController>(() => AdvertiserLeadsController());
  }
}
