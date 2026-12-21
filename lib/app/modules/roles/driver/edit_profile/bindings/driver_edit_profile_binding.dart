import 'package:get/get.dart';
import '../controller/driver_edit_profile_controller.dart';

class DriverEditProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DriverEditProfileController>(() => DriverEditProfileController());
  }
}
