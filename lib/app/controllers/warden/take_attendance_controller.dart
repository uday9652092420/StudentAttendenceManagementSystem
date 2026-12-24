import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:my_new_app/app/helpers/flutter_toast.dart';

import 'package:my_new_app/app/models/warden/HostelFloorModel.dart';
import 'package:my_new_app/app/models/warden/take_attendance_model.dart';
import 'package:my_new_app/app/repositories/wardenattendance/warden_repository.dart';

class TakeAttendanceController extends GetxController {
  final repository = WardenRepository();

  RxString blockId = "".obs;
  RxString blockName = "".obs;

  RxString selectedFloorId = "".obs;
  RxString floorName = "".obs;
  RxBool isSaving = false.obs;
  Rx<DateTime> attendanceDate = DateTime.now().obs;

  RxString selectedCourseId = "".obs;
  RxString selectedClassId = "".obs;
  RxList<Map<String, dynamic>> courses = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> classes = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> rosterOptions =
      <Map<String, dynamic>>[].obs;

  RxList<HostelFloorModel> floors = <HostelFloorModel>[].obs;

  RxList<StudentAttendanceModel> students = <StudentAttendanceModel>[].obs;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments as Map<String, dynamic>;

    blockId.value = args["blockId"] ?? "";
    blockName.value = args["blockName"] ?? "";

    final suppliedDate = args["attendanceDate"];
    if (suppliedDate is DateTime) {
      attendanceDate.value = suppliedDate;
    } else if (suppliedDate is String) {
      attendanceDate.value = DateTime.tryParse(suppliedDate) ?? DateTime.now();
    }

    selectedFloorId.value = args["floorId"] ?? "";
    floorName.value = args["floorName"] ?? "";

    loadBlockFloors();
  }

  List<Map<String, dynamic>> _extractList(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    if (value is Map) {
      for (final key in const ["data", "items", "courses", "classes", "rows"]) {
        final result = _extractList(value[key]);
        if (result.isNotEmpty) return result;
      }
    }
    return <Map<String, dynamic>>[];
  }

  Future<void> loadCourses() async {
    try {
      final response = await repository.getCourses();
      if (response?.statusCode != 200) return;

      courses.assignAll(_extractList(response!.data));
      classes.clear();
    } catch (_) {
      courses.clear();
      classes.clear();
    }
  }

  Future<void> changeCourse(String? courseId) async {
    selectedCourseId.value = courseId ?? "";
    selectedClassId.value = "";
    classes.clear();
    if (selectedCourseId.value.isNotEmpty) {
      try {
        final response =
            await repository.getClassesByCourse(selectedCourseId.value);
        if (response?.statusCode == 200) {
          classes.assignAll(_extractList(response!.data));
        }
      } catch (_) {
        classes.clear();
      }
    }
    await loadStudents();
  }

  Future<void> changeClass(String? classId) async {
    selectedClassId.value = classId ?? "";
    await loadStudents();
  }

  Future<void> loadBlockFloors() async {
    final response = await repository.getBlocksStructure();

    if (response == null || response.statusCode != 200) return;

    final List list = response.data;

    final block = list.firstWhere(
      (e) => e["id"] == blockId.value,
    );

    floors.assignAll(
      (block["floors"] as List)
          .map((e) => HostelFloorModel.fromJson(e))
          .toList(),
    );
    if (selectedFloorId.value.isEmpty && floors.isNotEmpty) {
      selectedFloorId.value = floors.first.id;
      floorName.value = floors.first.floorLabel;
    }

    await loadCourses();
    await loadStudents();
  }

  Future<void> loadStudents() async {
    students.clear();

    final date = DateFormat("yyyy-MM-dd").format(attendanceDate.value);

    final rosterResponse = await repository.getFloorStudents(
      buildingId: blockId.value,
      floorId: selectedFloorId.value,
      courseId: selectedCourseId.value,
      classId: selectedClassId.value,
    );
    if (rosterResponse == null || rosterResponse.statusCode != 200) return;

    final roster = _extractList(rosterResponse.data);
    students.assignAll(roster.map(StudentAttendanceModel.fromJson));

    // A new date has no session yet, so a null saved-session response is valid.
    // Overlay existing statuses when a session already exists.
    final savedResponse = await repository.getFloorAttendance(
      buildingId: blockId.value,
      floorId: selectedFloorId.value,
      date: date,
    );
    final savedData =
        savedResponse?.statusCode == 200 ? savedResponse?.data : null;
    final savedEntries = savedData is Map ? savedData["entries"] : null;
    if (savedEntries is List) {
      final byStudentId = <String, Map<String, dynamic>>{
        for (final entry in savedEntries.whereType<Map>())
          (entry["student_id"] ?? entry["studentId"]).toString():
              Map<String, dynamic>.from(entry),
      };
      for (final student in students) {
        final saved = byStudentId[student.studentId];
        if (saved != null) {
          final restored = StudentAttendanceModel.fromJson(saved);
          student.status = restored.status;
          student.remarks = restored.remarks;
        }
      }
      students.refresh();
    }
  }

  String _statusToApi(String status) {
    switch (status) {
      case "Present":
        return "present";

      case "Absent":
        return "absent";

      case "Leave":
        return "leave";

      case "Sick":
        return "sick";
      case "Missing":
        return "missing";

      default:
        return "present";
    }
  }

  Future<void> changeFloor(String floorId) async {
    selectedFloorId.value = floorId;

    final floor = floors.firstWhere(
      (e) => e.id == floorId,
    );

    floorName.value = floor.floorLabel;

    selectedFloorId.value = floor.id;

    await loadCourses();
    await loadStudents();
  }

  int get totalStudents => students.length;

  int get presentCount => students.where((e) => e.status == "Present").length;

  int get absentCount => students.where((e) => e.status == "Absent").length;

  int get leaveCount => students.where((e) => e.status == "Leave").length;

  int get sickCount => students.where((e) => e.status == "Sick").length;
  int get missingCount => students.where((e) => e.status == "Missing").length;

  void cycleAttendanceStatus(StudentAttendanceModel student) {
    const statuses = ["Present", "Absent", "Leave", "Sick", "Missing"];
    final currentIndex = statuses.indexOf(student.status);
    final nextIndex =
        currentIndex < 0 ? 0 : (currentIndex + 1) % statuses.length;
    student.status = statuses[nextIndex];
    students.refresh();
  }

  Future<void> saveAttendance({bool submit = false}) async {
    if (isSaving.value || students.isEmpty) return;
    if (students.any((s) => s.status == "Out Pass")) {
      errorToast("Update legacy Out Pass entries before saving.".tr);
      return;
    }
    var saved = false;

    isSaving.value = true;

    try {
      final body = {
        "attendanceDate": DateFormat("yyyy-MM-dd").format(attendanceDate.value),
        "buildingId": blockId.value,
        "floorId": selectedFloorId.value,
        "entries": students.map((student) {
          return {
            "hostelAdmissionId": student.hostelAdmissionId,
            "studentId": student.studentId,
            "studentCode": student.rollNo,
            "studentName": student.studentName,
            "roomId": student.roomId,
            "roomNo": student.roomNo,
            "bedNo": student.bedNo,
            "attendanceStatus": _statusToApi(student.status),
            "remarks": student.remarks.isEmpty ? null : student.remarks,
            "biometricStatus": "manual",
            "biometricTime": null,
          };
        }).toList(),
      };

      final response = await repository.saveAttendance(body);

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        saved = true;
        if (submit) {
          final data = response.data;
          final id = data is Map ? data["sessionId"]?.toString().trim() : null;
          if (id == null || id.isEmpty) {
            errorToast("Draft saved, but session ID is missing.".tr);
            return;
          }
          final result = await repository.submitAttendance(id);
          if (result?.statusCode != 200) {
            final details = result?.data;
            final message =
                details is Map ? details["error"] ?? details["message"] : null;
            errorToast("Draft saved. Submission failed.".tr +
                (message == null ? "" : " $message"));
            return;
          }
        }
        successToast(
            submit ? "Attendance submitted successfully".tr : "Draft saved".tr);
        Get.back(result: true);
      } else {
        errorToast(
          response?.data?["error"] ??
              response?.data?["message"] ??
              "Failed to save attendance",
        );
      }
    } catch (_) {
      errorToast(saved
          ? "Draft saved. Check submission status before retrying.".tr
          : "Could not confirm attendance save.".tr);
    } finally {
      isSaving.value = false;
    }
  }
}
