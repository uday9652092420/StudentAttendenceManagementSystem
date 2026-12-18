import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:my_new_app/app/custome_widgets/app_language_switcher.dart';
import 'package:my_new_app/app/models/kitchen/kitchen_roster_student_model.dart';
import 'package:my_new_app/app/routes/app_routes.dart';
import 'package:my_new_app/app/theme/app_theme.dart';

import 'package:my_new_app/app/controllers/kitchen/kitchen_dashboard_controller.dart';

class KitchenDashboardView extends GetView<KitchenDashboardController> {
  const KitchenDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Kitchen Supervisor Dashboard".tr,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          AppLanguageSwitcher(
            onLanguageChanged: (_) async => controller.refreshLocalizedNames(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            color: Colors.white,
            onPressed: () async {
              final logout = await Get.dialog<bool>(
                AlertDialog(
                  backgroundColor: AppColors.bgLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Text(
                    "Logout".tr,
                    style: TextStyle(
                        color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                  content: Text(
                    "Are you sure you want to logout?".tr,
                    style: TextStyle(color: Colors.black87),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(result: false),
                      child: Text(
                        "Cancel".tr,
                        style: TextStyle(color: Colors.black87),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text("Logout".tr),
                    ),
                  ],
                ),
              );

              if (logout == true) {
                await SharedPrefsHelper.clearAuthState();
                Get.offAllNamed(Routes.login);
              }
            },
          ),
        ],
      ),
      body: Obx(
        () => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.black,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      color: Colors.black,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Date".tr,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat("EEEE, dd MMMM yyyy")
                              .format(DateTime.now()),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              /// Today's Meal Count
              Row(
                children: [
                  Expanded(
                    child: _mealCard(
                      "Breakfast",
                      controller.breakfastCount.value,
                      Colors.orange,
                      Icons.free_breakfast,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _mealCard(
                      "Lunch",
                      controller.lunchCount.value,
                      Colors.green,
                      Icons.lunch_dining,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _mealCard(
                      "Dinner",
                      controller.dinnerCount.value,
                      Colors.deepPurple,
                      Icons.dinner_dining,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: controller.selectedMeal.value,
                  decoration: InputDecoration(
                    labelText: "Meal Type".tr,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: controller.mealTypes
                      .map(
                        (e) => DropdownMenuItem<String>(
                          value: e,
                          child: Text(e),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      controller.changeMeal(value);
                    }
                  },
                ),
              ),

              const SizedBox(height: 25),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Meal Forecast Students".tr,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(() {
                if (controller.isForecastLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.forecastStudents.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text("No Forecast Students Found".tr),
                    ),
                  );
                }
                return Column(
                  children: controller.forecastStudents.map((student) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    student.displayName,
                                    textDirection:
                                        Get.locale?.languageCode == "ur"
                                            ? ui.TextDirection.rtl
                                            : ui.TextDirection.ltr,
                                    textAlign: Get.locale?.languageCode == "ur"
                                        ? TextAlign.right
                                        : TextAlign.left,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${"Roll No".tr}: "
                                    "${student.rollNo.isNotEmpty ? student.rollNo : student.displayStudentId}",
                                  ),
                                  if (student.courseName.isNotEmpty ||
                                      student.className.isNotEmpty)
                                    Text(
                                      [
                                        if (student.courseName.isNotEmpty)
                                          student.courseName,
                                        if (student.className.isNotEmpty)
                                          student.className,
                                      ].join(" - "),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            PopupMenuButton<bool>(
                              enabled: !student.isSavingStatus,
                              onSelected: (consumed) =>
                                  controller.updateForecastStudentStatus(
                                student,
                                consumed,
                              ),
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: true,
                                  child: Text("Consumed".tr),
                                ),
                                PopupMenuItem(
                                  value: false,
                                  child: Text("Not Consumed".tr),
                                ),
                              ],
                              child: Chip(
                                avatar: student.isSavingStatus
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Icon(
                                        student.hasSavedStatus
                                            ? student.consumed
                                                ? Icons.check_circle
                                                : Icons.cancel_outlined
                                            : Icons.edit_outlined,
                                        size: 18,
                                      ),
                                label: Text(
                                  student.isSavingStatus
                                      ? "Saving Meal Statuses".tr
                                      : student.hasSavedStatus
                                          ? student.consumed
                                              ? "Consumed".tr
                                              : "Not Consumed".tr
                                          : "Update Status".tr,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              }),

              const SizedBox(height: 25),

              /// Load Student Roster
              SizedBox(
                width: double.infinity,
                height: 55,
                child: Obx(
                  () => ElevatedButton.icon(
                    icon: controller.isStudentsLoading.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.people_alt_outlined),
                    label: Text(
                      controller.isStudentsLoading.value
                          ? "Loading Students".tr
                          : "Load Students".tr,
                      style: const TextStyle(fontSize: 18),
                    ),
                    onPressed: controller.isStudentsLoading.value ||
                            controller.isSavingStudentStatuses.value
                        ? null
                        : controller.loadStudents,
                  ),
                ),
              ),

              const SizedBox(height: 12),
              _loadedStudentsSection(),

              const SizedBox(height: 25),

              controller.recentScans.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("No Records Found".tr),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.recentScans.length,
                      itemBuilder: (_, index) {
                        final student = controller.recentScans[index];

                        return Card(
                          color: Colors.white,
                          elevation: 3,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue,
                              child: Text(
                                student.rollNo.isEmpty
                                    ? "-"
                                    : student.rollNo.substring(0, 1),
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            title: Text(
                              student.displayName,
                              textDirection: Get.locale?.languageCode == "ur"
                                  ? ui.TextDirection.rtl
                                  : ui.TextDirection.ltr,
                              textAlign: Get.locale?.languageCode == "ur"
                                  ? TextAlign.right
                                  : TextAlign.left,
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${"Student ID".tr} ${student.displayId}",
                                ),
                                Text("${"Roll No :".tr} ${student.rollNo}"),
                                Text("${"Meal :".tr} ${student.mealType}"),
                                Text("${"Room :".tr} ${student.roomNo}"),
                              ],
                            ),
                            trailing: Text(
                              DateFormat("dd MMM yyyy hh:mm a").format(
                                DateTime.parse(student.scannedTime).toLocal(),
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loadedStudentsSection() {
    return Obx(() {
      if (controller.isStudentsLoading.value) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (!controller.hasLoadedStudents.value) {
        return const SizedBox.shrink();
      }
      if (controller.loadedStudents.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text("No Students Found".tr),
          ),
        );
      }

      final hasUnsavedStatuses =
          controller.loadedStudents.any((student) => !student.isSaved);
      return Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Loaded Students".tr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ),
          const SizedBox(height: 8),
          ...controller.loadedStudents.map(_studentStatusCard),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              icon: controller.isSavingStudentStatuses.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                controller.isSavingStudentStatuses.value
                    ? "Saving Meal Statuses".tr
                    : hasUnsavedStatuses
                        ? "Save Meal Statuses".tr
                        : "All Statuses Saved".tr,
              ),
              onPressed: hasUnsavedStatuses &&
                      !controller.isSavingStudentStatuses.value
                  ? controller.saveStudentStatuses
                  : null,
            ),
          ),
        ],
      );
    });
  }

  Widget _studentStatusCard(KitchenRosterStudentModel student) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.displayName,
                    textDirection: Get.locale?.languageCode == "ur"
                        ? ui.TextDirection.rtl
                        : ui.TextDirection.ltr,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text("${"Roll No".tr}: ${student.rollNo}"),
                  if (student.isSaved)
                    Text(
                      "Saved".tr,
                      style: const TextStyle(color: Colors.green),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Obx(
              () => FilterChip(
                avatar: Icon(
                  student.consumed ? Icons.check_circle : Icons.cancel_outlined,
                  size: 18,
                ),
                label: Text(
                  student.consumed ? "Consumed".tr : "Not Consumed".tr,
                ),
                selected: student.consumed,
                onSelected: controller.isSavingStudentStatuses.value
                    ? null
                    : (consumed) =>
                        controller.toggleConsumed(student, consumed),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mealCard(
    String title,
    int value,
    Color color,
    IconData icon,
  ) {
    return Card(
      elevation: 5,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(9),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 18,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 34,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 30,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
