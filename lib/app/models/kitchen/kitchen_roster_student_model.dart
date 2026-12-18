import 'package:get/get.dart';

class KitchenRosterStudentModel {
  final String studentId;
  final String studentCode;
  final String rollNo;
  final String studentName;
  final String studentNameUrdu;
  final String courseName;
  final String className;
  bool consumed = false;
  bool isSaved = false;

  KitchenRosterStudentModel({
    required this.studentId,
    required this.studentCode,
    required this.rollNo,
    required this.studentName,
    required this.studentNameUrdu,
    required this.courseName,
    required this.className,
  });

  factory KitchenRosterStudentModel.fromJson(Map<String, dynamic> json) {
    String firstValue(List<String> keys) {
      for (final key in keys) {
        final value = json[key]?.toString().trim() ?? "";
        if (value.isNotEmpty) return value;
      }
      return "";
    }

    final studentCode = firstValue([
      "studentCode",
      "student_code",
      "rollNo",
      "roll_no",
      "rollNumber",
      "roll_number",
    ]);

    return KitchenRosterStudentModel(
      studentId: firstValue([
        "studentId",
        "student_id",
        "studentMasterId",
        "student_master_id",
        "id",
      ]),
      studentCode: studentCode,
      rollNo: firstValue([
        "rollNo",
        "roll_no",
        "rollNumber",
        "roll_number",
        "studentCode",
        "student_code",
        "admissionNo",
        "admission_no",
      ]),
      studentName: firstValue([
        "studentName",
        "student_name",
        "name",
      ]),
      studentNameUrdu: firstValue([
        "studentNameUrdu",
        "student_name_urdu",
      ]),
      courseName: firstValue(["courseName", "course_name"]),
      className: firstValue(["className", "class_name"]),
    );
  }

  String get displayName =>
      Get.locale?.languageCode == "ur" && studentNameUrdu.trim().isNotEmpty
          ? studentNameUrdu
          : studentName;
}
