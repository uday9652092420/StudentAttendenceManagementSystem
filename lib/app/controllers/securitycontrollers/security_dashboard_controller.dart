import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/helpers/flutter_toast.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';

import '../../routes/app_routes.dart';
import '../../repositories/security/movement_repository.dart';

class SecurityDashboardController extends GetxController {
  final GatePassRepository repository = GatePassRepository();

  final gatePassNoController = TextEditingController();
  final studentNameController = TextEditingController();
  final studentIdController = TextEditingController();
  final courseController = TextEditingController();
  final classController = TextEditingController();

  final RxList<Map<String, dynamic>> gatePassResults =
      <Map<String, dynamic>>[].obs;
  final RxString selectedGatePassId = "".obs;

  RxBool isLoading = false.obs;

  Future<void> searchGatePasses() async {
    final hasFilter = [
      gatePassNoController,
      studentNameController,
      studentIdController,
      courseController,
      classController,
    ].any((controller) => controller.text.trim().isNotEmpty);

    if (!hasFilter) {
      errorToast("Enter at least one search value".tr);
      return;
    }

    try {
      isLoading.value = true;
      final onlyGatePassNumber =
          gatePassNoController.text.trim().isNotEmpty &&
          studentNameController.text.trim().isEmpty &&
          studentIdController.text.trim().isEmpty &&
          courseController.text.trim().isEmpty &&
          classController.text.trim().isEmpty;
      final response = onlyGatePassNumber
          ? await repository.getGatePassByNumber(gatePassNoController.text)
          : await repository.searchGatePasses(
              gatePassNo: gatePassNoController.text,
              studentName: studentNameController.text,
              studentId: studentIdController.text,
              courseName: courseController.text,
              className: classController.text,
            );
      final payload = response?.data;
      final data = payload is Map && payload["data"] != null
          ? payload["data"]
          : payload;
      gatePassResults.assignAll(
        data is List
            ? data
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .toList()
            : data is Map
                ? [Map<String, dynamic>.from(data)]
                : <Map<String, dynamic>>[],
      );
      selectedGatePassId.value = "";
      if (gatePassResults.isEmpty) {
        errorToast("No active gate passes found".tr);
      }
    } on DioException catch (error) {
      final data = error.response?.data;
      errorToast(
        data is Map && data["message"] != null
            ? data["message"].toString()
            : "Unable to search gate passes".tr,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void openGatePass(Map<String, dynamic> gatePass) {
    final id = (gatePass["gatePassId"] ?? gatePass["gate_pass_id"] ?? "")
        .toString()
        .trim();
    if (id.isEmpty) {
      errorToast("Gate pass ID is missing".tr);
      return;
    }
    Get.toNamed(Routes.addMovement, arguments: id);
  }

  void selectGatePass(String? id) {
    selectedGatePassId.value = id ?? "";
  }

  void openSelectedGatePass() {
    final selected = gatePassResults.firstWhereOrNull((pass) {
      final id = (pass["gatePassId"] ?? pass["gate_pass_id"] ?? "")
          .toString();
      return id == selectedGatePassId.value;
    });
    if (selected == null) {
      errorToast("Select a gate pass first".tr);
      return;
    }
    openGatePass(selected);
  }

  void clearGatePassSearch() {
    gatePassNoController.clear();
    studentNameController.clear();
    studentIdController.clear();
    courseController.clear();
    classController.clear();
    gatePassResults.clear();
    selectedGatePassId.value = "";
  }

  @override
  void onClose() {
    gatePassNoController.dispose();
    studentNameController.dispose();
    studentIdController.dispose();
    courseController.dispose();
    classController.dispose();
    super.onClose();
  }

//logout
  Future<void> logout() async {
    await SharedPrefsHelper.clearAuthState();

    Get.offAllNamed(Routes.login);
  }

}
