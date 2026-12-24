import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/custome_widgets/app_language_switcher.dart';
import 'package:my_new_app/app/custome_widgets/logout.dart';
import 'package:my_new_app/app/theme/app_theme.dart';

import '../../controllers/securitycontrollers/security_dashboard_controller.dart';

class SecurityDashboard extends StatelessWidget {
  SecurityDashboard({super.key});

  final SecurityDashboardController controller =
      Get.put(SecurityDashboardController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.blue,
        title: Text(
          "Security Management".tr,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              final result = await Get.dialog<bool>(
                AlertDialog(
                  backgroundColor: AppColors.bgLight,
                  title: Text('Logout'.tr),
                  content: Text('Are you sure you want to logout?'.tr),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(result: false),
                      child: Text('No'.tr),
                    ),
                    ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      child: Text('Yes'.tr),
                    ),
                  ],
                ),
              );
              if (result == true) await logout();
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
          const AppLanguageSwitcher(),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Search Assigned Gate Pass".tr,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Search by gate pass number, student, course, or class.".tr,
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 16),
              _searchField(controller.gatePassNoController, "Gate Pass No".tr,
                  Icons.confirmation_number_outlined),
              _searchField(controller.studentNameController, "Student Name".tr,
                  Icons.person_outline),
              _searchField(controller.studentIdController, "Student ID".tr,
                  Icons.badge_outlined),
              _searchField(controller.courseController, "Course".tr,
                  Icons.menu_book_outlined),
              _searchField(controller.classController, "Class".tr,
                  Icons.class_outlined),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => ElevatedButton.icon(
                        onPressed: controller.isLoading.value
                            ? null
                            : controller.searchGatePasses,
                        icon: const Icon(Icons.search),
                        label: Text("Search Gate Passes".tr),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: controller.clearGatePassSearch,
                    child: Text("Clear".tr),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.gatePassResults.isEmpty) {
                  return const SizedBox.shrink();
                }
                final selectedValue = controller.selectedGatePassId.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      value: controller.gatePassResults.any((pass) {
                        final id = (pass["gatePassId"] ??
                                pass["gate_pass_id"] ??
                                "")
                            .toString();
                        return id == selectedValue;
                      })
                          ? selectedValue
                          : null,
                      decoration: InputDecoration(
                        labelText: "Select Gate Pass".tr,
                        prefixIcon: const Icon(Icons.confirmation_number),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      hint: Text("Select a gate pass".tr),
                      items: controller.gatePassResults.map((pass) {
                        final id = (pass["gatePassId"] ??
                                pass["gate_pass_id"] ??
                                "")
                            .toString();
                        final number = (pass["gatePassNo"] ??
                                pass["gate_pass_no"] ??
                                "-")
                            .toString();
                        final student = (pass["studentName"] ??
                                pass["student_name"] ??
                                "-")
                            .toString();
                        final course = (pass["courseName"] ??
                                pass["course_name"] ??
                                "-")
                            .toString();
                        final className = (pass["className"] ??
                                pass["class_name"] ??
                                "-")
                            .toString();
                        return DropdownMenuItem<String>(
                          value: id,
                          child: Text(
                            "$number - $student ($course / $className)",
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: controller.selectGatePass,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: controller.openSelectedGatePass,
                      icon: const Icon(Icons.login),
                      label: Text("Open In/Out Movement".tr),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _searchField(
    TextEditingController textController,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: textController,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

}
