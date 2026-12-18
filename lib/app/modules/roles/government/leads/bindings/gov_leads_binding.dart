import 'package:get/get.dart';
import '../controllers/gov_leads_controller.dart';

class GovLeadsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GovLeadsController>(() => GovLeadsController());
  }
}
