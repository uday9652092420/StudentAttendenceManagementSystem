import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/controllers/warden/take_attendance_controller.dart';
import 'package:my_new_app/app/custome_widgets/app_language_switcher.dart';
import 'package:my_new_app/app/models/warden/take_attendance_model.dart';
import 'package:intl/intl.dart';

class TakeAttendanceView extends GetView<TakeAttendanceController> {
  const TakeAttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // full white background
      appBar: AppBar(
        backgroundColor: Colors.blue,
        centerTitle: true,
        title: Text(
          "Take Attendance".tr,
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
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Obx(() => OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.blue),
                      foregroundColor: Colors.black,
                    ),
                    onPressed:
                        controller.isSaving.value || controller.students.isEmpty
                            ? null
                            : () => controller.saveAttendance(),
                    child: Text("Save Draft".tr),
                  )),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Obx(
                () => ElevatedButton(
                  onPressed:
                      controller.isSaving.value || controller.students.isEmpty
                          ? null
                          : () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text("Submit floor attendance?".tr),
                                  content: Text(
                                      "This submits the entire floor for this date, not just the visible class. Save a draft if other students still need to be marked."
                                          .tr),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: Text("Cancel".tr)),
                                    FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: Text("Submit".tr)),
                                  ],
                                ),
                              );
                              if (confirmed == true && context.mounted) {
                                await controller.saveAttendance(submit: true);
                              }
                            },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: controller.isSaving.value
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text("Submit Attendance".tr),
                ),
              ),
            ),
          ],
        ),
      ),
      body: Container(
        color: Colors.white,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// FILTER SECTION
              Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      TextFormField(
                        readOnly: true,
                        initialValue: DateFormat('dd MMM yyyy')
                            .format(controller.attendanceDate.value),
                        decoration: InputDecoration(
                          labelText: "Date".tr,
                          labelStyle: const TextStyle(color: Colors.black),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => TextFormField(
                          readOnly: true,
                          initialValue: controller.blockName.value,
                          decoration: InputDecoration(
                            labelText: "Hostel Block".tr,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => DropdownButtonFormField<String>(
                          initialValue: controller.selectedFloorId.value,
                          decoration: InputDecoration(
                            labelText: "Floor".tr,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: controller.floors.map((floor) {
                            return DropdownMenuItem<String>(
                              value: floor.id,
                              child: Text(floor.floorLabel),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              controller.changeFloor(value);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => DropdownButtonFormField<String>(
                          value: controller.selectedCourseId.value.isEmpty
                              ? null
                              : controller.selectedCourseId.value,
                          decoration: InputDecoration(
                            labelText: "Course".tr,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: [
                            DropdownMenuItem<String>(
                              value: "",
                              child: Text("All Courses".tr),
                            ),
                            ...controller.courses.map(
                              (course) => DropdownMenuItem<String>(
                                value: _itemId(course),
                                child: Text(_itemName(course)),
                              ),
                            ),
                          ],
                          onChanged: controller.changeCourse,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => DropdownButtonFormField<String>(
                          value: controller.selectedClassId.value.isEmpty
                              ? null
                              : controller.selectedClassId.value,
                          decoration: InputDecoration(
                            labelText: "Class".tr,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: [
                            DropdownMenuItem<String>(
                              value: "",
                              child: Text("All Classes".tr),
                            ),
                            ...controller.classes.map(
                              (item) => DropdownMenuItem<String>(
                                value: _itemId(item),
                                child: Text(_itemName(item)),
                              ),
                            ),
                          ],
                          onChanged: controller.changeClass,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Obx(
                () => Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    _countText(
                        "Total Students", controller.totalStudents.toString()),
                    _countText("Present", controller.presentCount.toString()),
                    _countText("Absent", controller.absentCount.toString()),
                    _countText("Leave", controller.leaveCount.toString()),
                    _countText("Sick", controller.sickCount.toString()),
                    _countText("Missing", controller.missingCount.toString()),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              /// SEARCH
              TextField(
                decoration: InputDecoration(
                  hintText: "Search by Name / ID".tr,
                  hintStyle: const TextStyle(color: Colors.black54),
                  prefixIcon: const Icon(Icons.search, color: Colors.blue),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.blue),
                  ),
                ),
                style: const TextStyle(color: Colors.black),
              ),

              const SizedBox(height: 20),

              Obx(() {
                return Table(
                  border: TableBorder.all(
                    color: Colors.grey,
                    width: 1,
                  ),
                  columnWidths: const {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(4),
                    2: FlexColumnWidth(3),
                    3: FlexColumnWidth(4),
                  },
                  children: [
                    /// Header
                    TableRow(
                      decoration: BoxDecoration(
                        color: Colors.white,
                      ),
                      children: [
                        Padding(
                          padding: EdgeInsets.all(10),
                          child: Center(
                            child: Text(
                              "Room No".tr,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(10),
                          child: Center(
                            child: Text(
                              "Student Name".tr,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(10),
                          child: Center(
                            child: Text(
                              "Status".tr,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(10),
                          child: Center(
                            child: Text(
                              "Remarks".tr,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),

                    ...controller.students.map(
                      (student) => TableRow(
                        children: [
                          /// Room No
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Center(
                              child: Text(student.roomNo),
                            ),
                          ),

                          /// Student Name
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.displayName,
                                  textDirection:
                                      Get.locale?.languageCode == "ur"
                                          ? ui.TextDirection.rtl
                                          : ui.TextDirection.ltr,
                                ),
                                if (student.displayId.isNotEmpty)
                                  Text(
                                    "${"Student ID".tr}: ${student.displayId}",
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          /// Status
                          Padding(
                            padding: const EdgeInsets.all(6),
                            child: Center(child: _statusButton(student)),
                          ),

                          /// Remarks
                          Padding(
                            padding: const EdgeInsets.all(6),
                            child: TextFormField(
                              initialValue: student.remarks,
                              decoration: InputDecoration(
                                hintText: "Remarks".tr,
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) {
                                student.remarks = value;
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              })
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.blue),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(value, style: const TextStyle(color: Colors.black)),
        ),
      ],
    );
  }

  String _itemId(Map<String, dynamic> item) {
    return (item["id"] ??
            item["courseId"] ??
            item["course_id"] ??
            item["classId"] ??
            item["class_id"] ??
            "")
        .toString();
  }

  String _itemName(Map<String, dynamic> item) {
    return (item["name"] ??
            item["courseName"] ??
            item["course_name"] ??
            item["className"] ??
            item["class_name"] ??
            item["label"] ??
            "")
        .toString();
  }

  Widget _countText(String title, String value) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 14, color: Colors.black),
        children: [
          TextSpan(
            text: "${title.tr} : ",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusButton(StudentAttendanceModel student) {
    final color = _statusColor(student.status);
    final marker = _statusMarker(student.status);
    final statusLabel = student.status.tr;
    final actionLabel = "Tap to change status".tr;
    return Tooltip(
      message: "$statusLabel - $actionLabel",
      child: Semantics(
        button: true,
        label: "$statusLabel. $actionLabel",
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => controller.cycleAttendanceStatus(student),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 42,
            width: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color, width: 2),
            ),
            child: Text(
              marker,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case "Present":
        return Colors.green;
      case "Absent":
        return Colors.red;
      case "Leave":
        return Colors.orange;
      case "Missing":
        return Colors.deepPurple;
      default:
        return Colors.amber;
    }
  }

  String _statusMarker(String status) {
    if (Get.locale?.languageCode == "ur") {
      switch (status) {
        case "Present":
          return "ح";
        case "Absent":
          return "غ";
        case "Leave":
          return "ر";
        case "Sick":
          return "ب";
        case "Missing":
          return "م";
        default:
          return "ب";
      }
    }

    switch (status) {
      case "Present":
        return "P";
      case "Absent":
        return "A";
      case "Leave":
        return "L";
      case "Sick":
        return "S";
      case "Missing":
        return "M";
      default:
        return "O";
    }
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 95,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }
}
