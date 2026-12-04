import 'package:get/get.dart';
import '../controllers/schedule_slot_controller.dart';

class ScheduleSlotBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ScheduleSlotController>(() => ScheduleSlotController());
  }
}
