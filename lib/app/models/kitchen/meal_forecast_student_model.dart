import 'package:get/get.dart';

class MealForecastStudentModel {
  final String studentId;
  final String studentCode;
  final String rollNo;
  final String displayStudentId;
  final String studentName;
  final String studentNameUrdu;
  final String courseName;
  final String className;
  bool consumed;
  bool hasSavedStatus;
  bool isSavingStatus = false;

  MealForecastStudentModel({
    required this.studentId,
    required this.studentCode,
    required this.rollNo,
    required this.displayStudentId,
    required this.studentName,
    required this.studentNameUrdu,
    required this.courseName,
    required this.className,
    this.consumed = false,
    this.hasSavedStatus = false,
  });

  factory MealForecastStudentModel.fromJson(Map<String, dynamic> json) {
    final consumedValue = json["consumed"] ?? json["isConsumed"];
    return MealForecastStudentModel(
      studentId: (json["student_id"] ?? json["studentId"] ?? json["id"] ?? "")
          .toString(),
      studentCode: (json["student_code"] ??
              json["studentCode"] ??
              json["rollNo"] ??
              json["roll_no"] ??
              "")
          .toString(),
      rollNo: (json["rollNo"] ??
              json["roll_no"] ??
              json["student_code"] ??
              json["studentCode"] ??
              "")
          .toString(),
      displayStudentId: (json["display_student_id"] ??
              json["displayStudentId"] ??
              json["rollNo"] ??
              json["roll_no"] ??
              json["student_code"] ??
              json["studentCode"] ??
              json["student_id"] ??
              json["studentId"] ??
              "")
          .toString(),
      studentName:
          (json["student_name"] ?? json["studentName"] ?? json["name"] ?? "")
              .toString(),
      studentNameUrdu:
          (json["student_name_urdu"] ?? json["studentNameUrdu"] ?? "")
              .toString(),
      courseName: (json["course_name"] ?? json["courseName"] ?? "").toString(),
      className: (json["class_name"] ?? json["className"] ?? "").toString(),
      consumed: consumedValue == true ||
          consumedValue?.toString().toLowerCase() == "true",
      hasSavedStatus: consumedValue != null,
    );
  }

  String get displayName =>
      Get.locale?.languageCode == "ur" && studentNameUrdu.trim().isNotEmpty
          ? studentNameUrdu
          : studentName;
}
