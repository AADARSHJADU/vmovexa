import 'package:get/get.dart';
import '../controller/edge_device_detail_controller.dart';

class EdgeDeviceDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EdgeDeviceDetailController>(() => EdgeDeviceDetailController());
  }
}
