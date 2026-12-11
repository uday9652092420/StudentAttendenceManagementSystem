import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:my_new_app/app/controllers/dashboard/attendance_controller.dart';
import 'package:my_new_app/app/custome_widgets/app_language_switcher.dart';

class StudentAttendanceView extends GetView<AttendanceController> {
  const StudentAttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final String currentDate =
        DateFormat('dd MMM yyyy', 'en_US').format(DateTime.now());

    return Scaffold(
        backgroundColor: const Color(0xfff5f5f5),
        appBar: AppBar(
          backgroundColor: Colors.blue,
          elevation: 0,
          centerTitle: true,
          title: Text(
            "Period Wise Attendance".tr,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            AppLanguageSwitcher(
              onLanguageChanged: (_) async => controller.students.refresh(),
            ),
          ],
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                /// DATE CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xff2196F3),
                        Color(0xff1565C0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 55,
                        width: 55,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.calendar_month,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Today's Date".tr,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              currentDate,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// TOP CARD
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: controller.courseController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "Course Name".tr,
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          prefixIcon: const Icon(Icons.menu_book),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: controller.classController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "Class Name".tr,
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          prefixIcon: const Icon(Icons.class_),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: controller.periodController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "Current Period".tr,
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          prefixIcon: const Icon(Icons.schedule),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        runSpacing: 8,
                        spacing: 6,
                        children: [
                          _buildSummaryCard(
                            label: "Present",
                            value: "${controller.presentCount.value}",
                            color: Colors.green,
                            bgColor: Colors.green.withOpacity(0.1),
                            width: 58,
                          ),
                          _buildSummaryCard(
                            label: "Absent",
                            value: "${controller.absentCount.value}",
                            color: Colors.red,
                            bgColor: Colors.red.withOpacity(0.1),
                            width: 58,
                          ),
                          _buildSummaryCard(
                            label: "Sick",
                            value: "${controller.sickCount.value}",
                            color: Colors.orange,
                            bgColor: Colors.orange.withOpacity(0.1),
                            width: 58,
                          ),
                          _buildSummaryCard(
                            label: "Late",
                            value: "${controller.lateCount.value}",
                            color: Colors.amber,
                            bgColor: Colors.amber.withOpacity(0.1),
                            width: 58,
                          ),
                          _buildSummaryCard(
                            label: "Total",
                            value: "${controller.totalStudents.value}",
                            color: Colors.blue,
                            bgColor: Colors.blue.withOpacity(0.1),
                            width: 58,
                          ),
                        ],
                      ),
                      // /// COUNTS
                      // Row(
                      //   children: [
                      //     Expanded(
                      //       child: Container(
                      //         padding: const EdgeInsets.symmetric(
                      //           vertical: 14,
                      //         ),
                      //         decoration: BoxDecoration(
                      //           color: Colors.green.withOpacity(0.1),
                      //           borderRadius: BorderRadius.circular(12),
                      //         ),
                      //         child: Column(
                      //           children: [
                      //             const Text(
                      //               "Present Students",
                      //               style: TextStyle(
                      //                 color: Colors.green,
                      //                 fontWeight: FontWeight.w600,
                      //               ),
                      //             ),
                      //             const SizedBox(height: 5),
                      //             Text(
                      //               "${controller.presentCount.value}",
                      //               style: const TextStyle(
                      //                 color: Colors.green,
                      //                 fontSize: 22,
                      //                 fontWeight: FontWeight.bold,
                      //               ),
                      //             ),
                      //           ],
                      //         ),
                      //       ),
                      //     ),
                      //     const SizedBox(width: 12),
                      //     Expanded(
                      //       child: Container(
                      //         padding: const EdgeInsets.symmetric(
                      //           vertical: 14,
                      //         ),
                      //         decoration: BoxDecoration(
                      //           color: Colors.red.withOpacity(0.1),
                      //           borderRadius: BorderRadius.circular(12),
                      //         ),
                      //         child: Column(
                      //           children: [
                      //             const Text(
                      //               "Absent",
                      //               style: TextStyle(
                      //                 color: Colors.red,
                      //                 fontWeight: FontWeight.w600,
                      //               ),
                      //             ),
                      //             const SizedBox(height: 5),
                      //             Text(
                      //               "${controller.absentCount.value}",
                      //               style: const TextStyle(
                      //                 color: Colors.red,
                      //                 fontSize: 22,
                      //                 fontWeight: FontWeight.bold,
                      //               ),
                      //             ),
                      //           ],
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// STUDENTS LIST
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      /// HEADER
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              "Student ID".tr,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Text(
                              "Student Name".tr,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              "Status".tr,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Divider(height: 30),

                      /// STUDENTS
                      controller.students.isEmpty
                          ? Padding(
                              padding: EdgeInsets.all(20),
                              child: Center(
                                child: Text(
                                  "No Students Found".tr,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: controller.students.length,
                              separatorBuilder: (_, __) => const Divider(),
                              itemBuilder: (context, index) {
                                final student = controller.students[index];

                                return Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Text(student.displayStudentId),
                                    ),
                                    Expanded(
                                      flex: 4,
                                      child: Text(
                                        student.displayName,
                                        textDirection:
                                            Get.locale?.languageCode == "ur"
                                                ? ui.TextDirection.rtl
                                                : ui.TextDirection.ltr,
                                        textAlign:
                                            Get.locale?.languageCode == "ur"
                                                ? TextAlign.right
                                                : TextAlign.left,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: GestureDetector(
                                          onTap: controller
                                                  .studentAttendanceReadOnly
                                                  .value
                                              ? null
                                              : () => controller
                                                  .toggleAttendance(index),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 200,
                                            ),
                                            height: 42,
                                            width: 42,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: student.status == "P"
                                                  ? Colors.green
                                                      .withOpacity(0.12)
                                                  : student.status == "A"
                                                      ? Colors.red
                                                          .withOpacity(0.12)
                                                      : student.status == "S"
                                                          ? Colors.orange
                                                              .withOpacity(0.12)
                                                          : Colors.amber
                                                              .withOpacity(
                                                                  0.12),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: student.status == "P"
                                                    ? Colors.green
                                                    : student.status == "A"
                                                        ? Colors.red
                                                        : student.status == "S"
                                                            ? Colors.orange
                                                            : Colors.amber,
                                                width: 2,
                                              ),
                                            ),
                                            child: Text(
                                              _attendanceStatusMarker(
                                                student.status,
                                              ),
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: student.status == "P"
                                                    ? Colors.green
                                                    : student.status == "A"
                                                        ? Colors.red
                                                        : student.status == "S"
                                                            ? Colors.orange
                                                            : Colors.amber,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                /// SAVE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: controller.students.isEmpty ||
                            controller.studentAttendanceReadOnly.value
                        ? null
                        : () async {
                            await controller.saveAttendance();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      "Save Attendance".tr,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }));
  }

  String _attendanceStatusMarker(String status) {
    if (Get.locale?.languageCode != "ur") return status;
    switch (status.trim().toUpperCase()) {
      case "P":
        return "ح";
      case "A":
        return "غ";
      case "L":
        return "ر";
      case "S":
        return "ب";
      default:
        return status;
    }
  }

  Widget _buildSummaryCard({
    required String label,
    required String value,
    required Color color,
    required Color bgColor,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label.tr,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
