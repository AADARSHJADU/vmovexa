import 'package:get/get.dart';
import '../controllers/gov_live_tracking_controller.dart';

class GovLiveTrackingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GovLiveTrackingController>(
      () => GovLiveTrackingController(),
    );
  }
}
