import 'package:get/get.dart';
import 'package:my_new_app/app/controllers/warden/gate_pass_issue_controller.dart';

class GatePassIssueBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<GatePassIssueController>()) {
      Get.lazyPut<GatePassIssueController>(
        () => GatePassIssueController(),
        fenix: true,
      );
    }
  }
}
