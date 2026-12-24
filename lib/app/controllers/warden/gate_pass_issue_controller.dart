import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:intl/intl.dart';
import 'package:my_new_app/app/helpers/flutter_toast.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:my_new_app/app/models/warden/gate_pass_issue_model.dart';
import 'package:my_new_app/app/repositories/warden/gate_pass_issue_repository.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class GatePassApiException implements Exception {
  const GatePassApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GatePassIssueController extends GetxController {
  GatePassIssueController({GatePassIssueRepository? repository})
      : repository = repository ?? GatePassIssueRepository();

  final GatePassIssueRepository repository;

  final RxBool isListLoading = false.obs;
  final RxBool isFormLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isPrinting = false.obs;
  final RxBool isStudentsLoading = false.obs;
  final RxString listError = "".obs;
  final RxString formError = "".obs;
  final RxString classLoadDiagnostic = "".obs;
  final RxString roomLoadDiagnostic = "".obs;

  final RxList<GatePassIssueModel> gatePasses = <GatePassIssueModel>[].obs;
  final RxList<Map<String, dynamic>> courses = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> classes = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> hostelStudents =
      <Map<String, dynamic>>[].obs;
  final Rxn<Map<String, dynamic>> selectedStudent = Rxn<Map<String, dynamic>>();
  List<({String buildingId, String floorId})> _floorScopes = [];
  int _studentLoadGeneration = 0;

  final RxString gatePassId = "".obs;
  final RxString gatePassNo = "".obs;
  final RxString approvalStatus = "approved".obs;
  final RxString approvedBy = "".obs;
  final RxString selectedCourseId = "".obs;
  final RxString selectedCourseName = "".obs;
  final RxString selectedClassId = "".obs;
  final RxString selectedClassName = "".obs;
  final RxString selectedRoomNo = "".obs;
  final RxString reason = "".obs;
  final RxString otherReason = "".obs;
  final RxString outTime = "".obs;
  final RxString returnTime = "".obs;
  final RxString notes = "".obs;
  final Rxn<DateTime> issueDate = Rxn<DateTime>();
  final Rxn<DateTime> fromDate = Rxn<DateTime>();
  final Rxn<DateTime> toDate = Rxn<DateTime>();

  bool get isEditing => gatePassId.value.isNotEmpty;
  bool get canPrint =>
      gatePassId.value.isNotEmpty &&
      approvalStatus.value.trim().toLowerCase() != "pending_education";

  int get pendingCount =>
      gatePasses.where((pass) => pass.isPendingEducation).length;
  int get printedCount => gatePasses.where((pass) => pass.printed).length;

  List<Map<String, dynamic>> get courseOptions => _includeCurrentOption(
        courses,
        selectedCourseId.value,
        selectedCourseName.value,
        "course",
      );

  List<Map<String, dynamic>> get classOptions => _includeCurrentOption(
        classes,
        selectedClassId.value,
        selectedClassName.value,
        "class",
      );

  String get selectedStudentId {
    final student = selectedStudent.value;
    return student == null
        ? ""
        : _studentValue(student, const ["studentId", "student_id"]);
  }

  String studentName(Map<String, dynamic> student) => _studentValue(
        student,
        const ["studentName", "student_name", "name"],
      );

  String studentId(Map<String, dynamic> student) => _studentValue(
        student,
        const ["studentId", "student_id"],
      );

  GatePassIssueModel get currentPass => GatePassIssueModel(
        id: gatePassId.value,
        gatePassNo: gatePassNo.value,
        hostelAdmissionId: _studentValue(
          selectedStudent.value ?? const {},
          const ["hostelAdmissionId", "hostel_admission_id"],
        ),
        studentId: selectedStudentId,
        studentName: selectedStudent.value == null
            ? ""
            : studentName(selectedStudent.value!),
        roomNo: selectedRoomNo.value,
        courseId: selectedCourseId.value,
        courseName: selectedCourseName.value,
        classId: selectedClassId.value,
        className: selectedClassName.value,
        reason: reason.value,
        otherReason: otherReason.value,
        outTime: outTime.value,
        returnTime: returnTime.value,
        issueDate: _formatDate(issueDate.value),
        fromDate: _formatDate(fromDate.value),
        toDate: _formatDate(toDate.value),
        notes: notes.value,
        approvedBy: approvedBy.value,
        approvalStatus: approvalStatus.value,
        printed: false,
      );

  List<Map<String, dynamic>> get roomOptions {
    final rooms = <String>{};
    for (final student in _courseAndClassStudents) {
      final room = _studentValue(student, const ["roomNo", "room_no"]);
      if (room.isNotEmpty) rooms.add(room);
    }
    if (selectedRoomNo.value.isNotEmpty) rooms.add(selectedRoomNo.value);
    final sortedRooms = rooms.toList()..sort();
    return sortedRooms.map((roomNo) => {"roomNo": roomNo}).toList();
  }

  List<Map<String, dynamic>> get studentOptions {
    final options = _courseAndClassStudents
        .where(
          (student) =>
              selectedRoomNo.value.isEmpty ||
              _studentValue(student, const ["roomNo", "room_no"]) ==
                  selectedRoomNo.value,
        )
        .toList();
    final selected = selectedStudent.value;
    if (selected != null &&
        !options.any(
          (student) =>
              _studentValue(student, const ["studentId", "student_id"]) ==
              _studentValue(selected, const ["studentId", "student_id"]),
        )) {
      options.add(selected);
    }
    return options;
  }

  List<Map<String, dynamic>> get _courseAndClassStudents {
    return hostelStudents.where((student) {
      if (selectedCourseId.value.isNotEmpty) {
        final studentCourseId =
            _studentValue(student, const ["courseId", "course_id"]);
        final studentCourseName =
            _studentValue(student, const ["courseName", "course_name"]);
        if (studentCourseId.isNotEmpty
            ? studentCourseId != selectedCourseId.value
            : _normalize(studentCourseName) !=
                _normalize(selectedCourseName.value)) {
          return false;
        }
      }
      if (selectedClassId.value.isNotEmpty) {
        final studentClassId =
            _studentValue(student, const ["classId", "class_id"]);
        final studentClassName =
            _studentValue(student, const ["className", "class_name"]);
        if (studentClassId.isNotEmpty
            ? studentClassId != selectedClassId.value
            : _normalize(studentClassName) !=
                _normalize(selectedClassName.value)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> loadGatePasses() async {
    if (isListLoading.value) return;
    isListLoading.value = true;
    listError.value = "";
    try {
      final response = await repository.getGatePasses();
      final data = _requireResponse(response, const {200});
      gatePasses.assignAll(
        _extractList(data).map(GatePassIssueModel.fromJson),
      );
    } on DioException catch (error) {
      listError.value = _dioMessage(error);
    } on GatePassApiException catch (error) {
      listError.value = error.message;
    } on FormatException catch (error) {
      listError.value = error.message;
    } finally {
      isListLoading.value = false;
    }
  }

  Future<void> initializeForm({String? id}) async {
    isFormLoading.value = true;
    formError.value = "";
    gatePassId.value = id?.trim() ?? "";
    gatePassNo.value = "";
    approvalStatus.value = "approved";
    selectedCourseId.value = "";
    selectedCourseName.value = "";
    selectedClassId.value = "";
    selectedClassName.value = "";
    selectedRoomNo.value = "";
    selectedStudent.value = null;
    _studentLoadGeneration++;
    isStudentsLoading.value = false;
    reason.value = "";
    otherReason.value = "";
    outTime.value = "";
    returnTime.value = "";
    notes.value = "";
    issueDate.value = DateTime.now();
    fromDate.value = DateTime.now();
    toDate.value = DateTime.now();
    courses.clear();
    classes.clear();
    hostelStudents.clear();
    _floorScopes = [];

    try {
      approvedBy.value = await SharedPrefsHelper.getString("fullName");
      GatePassIssueModel? existingPass;
      if (gatePassId.value.isNotEmpty) {
        final response = await repository.getGatePass(gatePassId.value);
        final data = _requireResponse(response, const {200});
        existingPass = GatePassIssueModel.fromJson(_unwrapMap(data));
      }

      final courseResponse = await repository.getCourses();
      courses.assignAll(
        _extractList(_requireResponse(courseResponse, const {200})),
      );

      final blocksResponse = await repository.getHostelBlocks();
      _floorScopes = _extractFloorScopes(
        _requireResponse(blocksResponse, const {200}),
      );
      if (_floorScopes.isEmpty) {
        throw const GatePassApiException("No hostel floors are available.");
      }

      if (existingPass != null) {
        await _populateExistingPass(existingPass);
      } else {
        final numberResponse = await repository.getNextGatePassNumber();
        final numberData = _unwrapMap(
          _requireResponse(numberResponse, const {200}),
        );
        gatePassNo.value = _readString(numberData, const [
          "gatePassNo",
          "gate_pass_no",
        ]);
        if (gatePassNo.value.isEmpty) {
          throw const FormatException(
            "The gate-pass number was missing from the server response.",
          );
        }
      }
    } on DioException catch (error) {
      formError.value = _dioMessage(error);
    } on GatePassApiException catch (error) {
      formError.value = error.message;
    } on FormatException catch (error) {
      formError.value = error.message;
    } finally {
      isFormLoading.value = false;
    }
  }

  Future<void> selectCourse(String? courseId) async {
    _studentLoadGeneration++;
    isStudentsLoading.value = false;
    classLoadDiagnostic.value = "";
    roomLoadDiagnostic.value = "";
    selectedCourseId.value = courseId ?? "";
    final course = _findById(courses, selectedCourseId.value);
    selectedCourseName.value =
        course == null ? "" : _optionName(course, "course");
    selectedClassId.value = "";
    selectedClassName.value = "";
    selectedRoomNo.value = "";
    selectedStudent.value = null;
    hostelStudents.clear();
    classes.clear();
    if (selectedCourseId.value.isEmpty) return;
    await _loadClasses(selectedCourseId.value);
  }

  Future<void> selectClass(String? classId) async {
    roomLoadDiagnostic.value = "";
    selectedClassId.value = classId ?? "";
    final selectedClass = _findById(classes, selectedClassId.value);
    selectedClassName.value =
        selectedClass == null ? "" : _optionName(selectedClass, "class");
    selectedRoomNo.value = "";
    selectedStudent.value = null;
    await _loadStudentsForSelection();
  }

  void selectRoom(String? roomNo) {
    selectedRoomNo.value = roomNo ?? "";
    selectedStudent.value = null;
  }

  void selectStudent(Map<String, dynamic>? student) {
    selectedStudent.value = student;
    if (student != null) {
      selectedRoomNo.value =
          _studentValue(student, const ["roomNo", "room_no"]);
    }
  }

  void selectStudentId(String? id) {
    if (id == null || id.isEmpty) {
      selectStudent(null);
      return;
    }
    for (final student in studentOptions) {
      if (_studentValue(student, const ["studentId", "student_id"]) == id) {
        selectStudent(student);
        return;
      }
    }
    selectStudent(null);
  }

  void setIssueDate(DateTime date) => issueDate.value = date;
  void setFromDate(DateTime date) => fromDate.value = date;
  void setToDate(DateTime date) => toDate.value = date;
  void setOutTime(String? time) => outTime.value = time ?? "";
  void setReturnTime(String? time) => returnTime.value = time ?? "";
  void setReason(String? value) => reason.value = value ?? "";

  Future<bool> saveGatePass() async {
    if (isSaving.value) return false;
    final student = selectedStudent.value;
    if (student == null) {
      errorToast("Please select a student.".tr);
      return false;
    }
    if (selectedCourseName.value.isEmpty ||
        selectedClassName.value.isEmpty ||
        selectedRoomNo.value.isEmpty) {
      errorToast("Please select a course, class, and room.".tr);
      return false;
    }
    if (reason.value.isEmpty) {
      errorToast("Please select a reason.".tr);
      return false;
    }
    if (reason.value == "Other" && otherReason.value.trim().isEmpty) {
      errorToast("Please enter the other reason.".tr);
      return false;
    }
    final startDate = fromDate.value;
    final endDate = toDate.value;
    final issued = issueDate.value;
    if (startDate == null || endDate == null || issued == null) {
      errorToast("Please select the issue and duration dates.".tr);
      return false;
    }
    if (endDate.isBefore(startDate)) {
      errorToast("The end date must be on or after the start date.".tr);
      return false;
    }

    final admissionId = _studentValue(
      student,
      const ["hostelAdmissionId", "hostel_admission_id"],
    );
    final studentId = _studentValue(student, const ["studentId", "student_id"]);
    final studentName = _studentValue(
      student,
      const ["studentName", "student_name", "name"],
    );
    if (admissionId.isEmpty || studentId.isEmpty || studentName.isEmpty) {
      errorToast("The selected student is missing required hostel details.".tr);
      return false;
    }

    final body = <String, dynamic>{
      "hostelAdmissionId": admissionId,
      "studentId": studentId,
      "studentName": studentName,
      "roomNo": selectedRoomNo.value,
      "courseName": selectedCourseName.value,
      "className": selectedClassName.value,
      "reason": reason.value,
      "otherReason": otherReason.value.trim(),
      if (outTime.value.isNotEmpty) "outTime": outTime.value,
      if (returnTime.value.isNotEmpty) "returnTime": returnTime.value,
      "issueDate": DateFormat("yyyy-MM-dd").format(issued),
      "fromDate": DateFormat("yyyy-MM-dd").format(startDate),
      "toDate": DateFormat("yyyy-MM-dd").format(endDate),
      "notes": notes.value.trim(),
    };

    isSaving.value = true;
    try {
      final response = isEditing
          ? await repository.updateGatePass(gatePassId.value, body)
          : await repository.createGatePass(body);
      final data = _requireResponse(response, const {200, 201, 202, 204});
      final responseMap = data is Map ? _unwrapMap(data) : <String, dynamic>{};
      final returnedId = _readString(
        responseMap,
        const ["id", "gatePassId", "gate_pass_id"],
      );
      if (returnedId.isNotEmpty) gatePassId.value = returnedId;
      final returnedNumber = _readString(
        responseMap,
        const ["gatePassNo", "gate_pass_no"],
      );
      if (returnedNumber.isNotEmpty) gatePassNo.value = returnedNumber;
      final returnedApproval = _readString(
        responseMap,
        const ["approvalStatus", "approval_status"],
      );
      if (returnedApproval.isNotEmpty) {
        approvalStatus.value = returnedApproval;
      }

      if (approvalStatus.value.trim().toLowerCase() == "pending_education") {
        successToast(
          "Gate pass submitted and is waiting for Education Team approval.".tr,
        );
      } else {
        successToast("Gate pass saved successfully.".tr);
      }
      return true;
    } on DioException catch (error) {
      errorToast(_dioMessage(error));
    } on GatePassApiException catch (error) {
      errorToast(error.message);
    } finally {
      isSaving.value = false;
    }
    return false;
  }

  Future<bool> printGatePass(GatePassIssueModel pass) async {
    if (pass.isPendingEducation) {
      errorToast(
        "Printing is unavailable until Education Team approval.".tr,
      );
      return false;
    }
    if (pass.id.isEmpty) {
      errorToast("This gate pass has no ID and cannot be printed.".tr);
      return false;
    }

    isPrinting.value = true;
    try {
      final document = pw.Document();
      document.addPage(
        pw.Page(
          build: (context) => pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  "HOSTEL GATE PASS",
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 18),
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: jsonEncode({"gatePassId": pass.id}),
                  width: 140,
                  height: 140,
                ),
                pw.SizedBox(height: 18),
                pw.Text("Gate Pass No: ${pass.gatePassNo}"),
                pw.Text("Student: ${pass.studentName}"),
                pw.Text("Room: ${pass.roomNo}"),
                pw.Text(
                    "Course / Class: ${pass.courseName} / ${pass.className}"),
                pw.Text("Reason: ${_passReason(pass)}"),
                pw.Text("Valid: ${pass.fromDate} to ${pass.toDate}"),
                if (pass.outTime.isNotEmpty || pass.returnTime.isNotEmpty)
                  pw.Text(
                    "Out: ${pass.outTime}  Return: ${pass.returnTime}",
                  ),
                if (pass.notes.isNotEmpty) pw.Text("Notes: ${pass.notes}"),
              ],
            ),
          ),
        ),
      );
      final printed = await Printing.layoutPdf(
        onLayout: (_) => document.save(),
      );
      if (!printed) return false;

      final response = await repository.markGatePassPrinted(pass.id);
      _requireResponse(response, const {200, 204});
      final index = gatePasses.indexWhere((item) => item.id == pass.id);
      if (index >= 0) gatePasses[index] = pass.copyWith(printed: true);
      successToast("Gate pass sent to printer.".tr);
      return true;
    } on DioException catch (error) {
      errorToast(_dioMessage(error));
    } on GatePassApiException catch (error) {
      errorToast(error.message);
    } finally {
      isPrinting.value = false;
    }
    return false;
  }

  Future<bool> archiveGatePass(GatePassIssueModel pass) async {
    if (pass.id.isEmpty) {
      errorToast("This gate pass has no ID and cannot be archived.".tr);
      return false;
    }
    try {
      final response = await repository.archiveGatePass(pass.id);
      _requireResponse(response, const {200, 202, 204});
      gatePasses.removeWhere((item) => item.id == pass.id);
      successToast("Gate pass archived.".tr);
      return true;
    } on DioException catch (error) {
      errorToast(_dioMessage(error));
    } on GatePassApiException catch (error) {
      errorToast(error.message);
    }
    return false;
  }

  Future<void> _populateExistingPass(GatePassIssueModel pass) async {
    gatePassId.value = pass.id.isEmpty ? gatePassId.value : pass.id;
    gatePassNo.value = pass.gatePassNo;
    approvalStatus.value = pass.approvalStatus;
    approvedBy.value =
        pass.approvedBy.isEmpty ? approvedBy.value : pass.approvedBy;
    selectedCourseId.value = pass.courseId;
    if (selectedCourseId.value.isEmpty) {
      selectedCourseId.value =
          _findIdByName(courses, pass.courseName, "course");
    }
    selectedCourseName.value = pass.courseName.isNotEmpty
        ? pass.courseName
        : _optionName(
            _findById(courses, selectedCourseId.value) ?? {},
            "course",
          );

    if (selectedCourseId.value.isNotEmpty) {
      await _loadClasses(selectedCourseId.value);
    }
    selectedClassId.value = pass.classId;
    if (selectedClassId.value.isEmpty) {
      selectedClassId.value = _findIdByName(classes, pass.className, "class");
    }
    selectedClassName.value = pass.className.isNotEmpty
        ? pass.className
        : _optionName(
            _findById(classes, selectedClassId.value) ?? {},
            "class",
          );
    if (selectedCourseId.value.isNotEmpty && selectedClassId.value.isNotEmpty) {
      await _loadStudentsForSelection();
    }
    selectedRoomNo.value = pass.roomNo;
    final matchingStudent = hostelStudents.where((student) {
      final admissionId = _studentValue(
          student, const ["hostelAdmissionId", "hostel_admission_id"]);
      final studentId =
          _studentValue(student, const ["studentId", "student_id"]);
      return (pass.hostelAdmissionId.isNotEmpty &&
              admissionId == pass.hostelAdmissionId) ||
          (pass.studentId.isNotEmpty && studentId == pass.studentId);
    });
    selectedStudent.value = matchingStudent.isEmpty
        ? {
            "hostelAdmissionId": pass.hostelAdmissionId,
            "studentId": pass.studentId,
            "studentName": pass.studentName,
            "roomNo": pass.roomNo,
            "courseName": pass.courseName,
            "className": pass.className,
          }
        : matchingStudent.first;

    reason.value = pass.reason;
    otherReason.value = pass.otherReason;
    outTime.value = pass.outTime;
    returnTime.value = pass.returnTime;
    notes.value = pass.notes;
    issueDate.value = _parseDate(pass.issueDate) ?? DateTime.now();
    fromDate.value = _parseDate(pass.fromDate) ?? issueDate.value;
    toDate.value = _parseDate(pass.toDate) ?? fromDate.value;
  }

  Future<void> _loadClasses(String courseId) async {
    classLoadDiagnostic.value =
        "Classes: loading classes/dropdown/by-course/$courseId";
    try {
      final response = await repository.getClasses(courseId);
      final data = _requireResponse(response, const {200, 304});
      final loadedClasses = _extractList(data);
      classes.assignAll(loadedClasses);
      classLoadDiagnostic.value =
          "Classes: HTTP ${response?.statusCode ?? "unknown"}; "
          "endpoint=classes/dropdown/by-course/$courseId; "
          "items=${loadedClasses.length}"
          "${response?.statusCode == 304 ? "; 304 has no response body in Flutter; check API/cache/reverse-proxy handling" : ""}";
    } on DioException catch (error) {
      classLoadDiagnostic.value =
          "Classes: HTTP ${error.response?.statusCode ?? "none"}; "
          "endpoint=classes/dropdown/by-course/$courseId; "
          "error=${_responseMessage(error.response?.data, error.message ?? "request failed")}";
      formError.value = _dioMessage(error);
      classes.clear();
    } on GatePassApiException catch (error) {
      classLoadDiagnostic.value =
          "Classes: endpoint=classes/dropdown/by-course/$courseId; "
          "error=${error.message}";
      formError.value = error.message;
      classes.clear();
    } on FormatException catch (error) {
      classLoadDiagnostic.value =
          "Classes: endpoint=classes/dropdown/by-course/$courseId; "
          "error=${error.message}";
      formError.value = error.message;
      classes.clear();
    }
  }

  Future<List<Map<String, dynamic>>> _loadStudentsFromFloors(
    List<({String buildingId, String floorId})> floorScopes, {
    required String courseId,
    required String classId,
  }) async {
    final responses = await Future.wait(
      floorScopes.map(
        (scope) => repository.getFloorStudents(
          buildingId: scope.buildingId,
          floorId: scope.floorId,
          courseId: courseId,
          classId: classId,
        ),
      ),
    );
    final students = <Map<String, dynamic>>[];
    final diagnostics = <String>[];
    for (final response in responses) {
      final data = _requireResponse(response, const {200, 304});
      final loadedStudents = _extractList(data).map(_normalizeStudent).toList();
      students.addAll(loadedStudents);
      diagnostics.add(
        "HTTP ${response?.statusCode ?? "unknown"} "
        "items=${loadedStudents.length}",
      );
    }
    roomLoadDiagnostic.value =
        "Rooms: hostel-student-attendance/floor/students; "
        "floors=${diagnostics.length}; ${diagnostics.join("; ")}";
    return students;
  }

  Future<void> _loadStudentsForSelection() async {
    final generation = ++_studentLoadGeneration;
    hostelStudents.clear();
    formError.value = "";
    if (selectedCourseId.value.isEmpty ||
        selectedClassId.value.isEmpty ||
        _floorScopes.isEmpty) {
      isStudentsLoading.value = false;
      return;
    }
    final courseId = selectedCourseId.value;
    final classId = selectedClassId.value;
    isStudentsLoading.value = true;
    try {
      final students = await _loadStudentsFromFloors(
        _floorScopes,
        courseId: courseId,
        classId: classId,
      );
      if (generation == _studentLoadGeneration) {
        hostelStudents.assignAll(students);
        roomLoadDiagnostic.value =
            "${roomLoadDiagnostic.value}; rooms=${roomOptions.length}";
      }
    } on DioException catch (error) {
      if (generation == _studentLoadGeneration) {
        roomLoadDiagnostic.value =
            "Rooms: hostel-student-attendance/floor/students; "
            "HTTP ${error.response?.statusCode ?? "none"}; "
            "error=${_responseMessage(error.response?.data, error.message ?? "request failed")}";
        formError.value = _dioMessage(error);
      }
    } on GatePassApiException catch (error) {
      if (generation == _studentLoadGeneration) {
        roomLoadDiagnostic.value =
            "Rooms: hostel-student-attendance/floor/students; "
            "error=${error.message}";
        formError.value = error.message;
      }
    } on FormatException catch (error) {
      if (generation == _studentLoadGeneration) {
        roomLoadDiagnostic.value =
            "Rooms: hostel-student-attendance/floor/students; "
            "error=${error.message}";
        formError.value = error.message;
      }
    } finally {
      if (generation == _studentLoadGeneration) {
        isStudentsLoading.value = false;
      }
    }
  }

  List<({String buildingId, String floorId})> _extractFloorScopes(
    dynamic response,
  ) {
    final scopes = <({String buildingId, String floorId})>[];
    for (final block in _extractList(response)) {
      final buildingId =
          _readString(block, const ["id", "buildingId", "building_id"]);
      final floors = _extractList(block["floors"]);
      for (final floor in floors) {
        final floorId = _readString(floor, const ["id", "floorId", "floor_id"]);
        if (buildingId.isNotEmpty && floorId.isNotEmpty) {
          scopes.add((buildingId: buildingId, floorId: floorId));
        }
      }
    }
    return scopes;
  }

  Map<String, dynamic> _normalizeStudent(Map<String, dynamic> student) {
    final normalized = Map<String, dynamic>.from(student);
    for (final key in const ["student", "studentInfo", "student_info"]) {
      final nested = student[key];
      if (nested is Map) normalized.addAll(Map<String, dynamic>.from(nested));
    }
    return normalized;
  }

  dynamic _requireResponse(Response? response, Set<int> successCodes) {
    if (response == null) {
      throw const GatePassApiException("No response received from the server.");
    }
    if (!successCodes.contains(response.statusCode)) {
      throw GatePassApiException(
        _responseMessage(
          response.data,
          "Request failed (HTTP ${response.statusCode ?? "unknown"}).",
        ),
      );
    }
    return response.data;
  }

  String _responseMessage(dynamic data, String fallback) {
    if (data is Map) {
      final message = data["message"] ?? data["error"];
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString().trim();
      }
    }
    return fallback;
  }

  String _dioMessage(DioException error) {
    final responseMessage = error.response == null
        ? null
        : _responseMessage(error.response?.data, "");
    if (responseMessage != null && responseMessage.isNotEmpty) {
      return responseMessage;
    }
    return error.message ?? "The request could not be completed.".tr;
  }

  Map<String, dynamic> _unwrapMap(dynamic value) {
    var current = value;
    for (var depth = 0; depth < 4; depth++) {
      if (current is! Map) {
        throw const FormatException("Unexpected server response.");
      }
      final map = Map<String, dynamic>.from(current);
      if (map["data"] is Map) {
        current = map["data"];
        continue;
      }
      return map;
    }
    throw const FormatException("Unexpected server response.");
  }

  List<Map<String, dynamic>> _extractList(dynamic value, [int depth = 0]) {
    if (depth > 5) return [];
    if (value is List) {
      return value
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    if (value is! Map) return [];

    final map = Map<String, dynamic>.from(value);
    for (final key in const [
      "data",
      "items",
      "results",
      "rows",
      "courses",
      "classes",
      "students",
      "blocks",
      "floors",
      "records",
    ]) {
      final nested = map[key];
      if (nested is List || nested is Map) {
        final result = _extractList(nested, depth + 1);
        if (result.isNotEmpty) return result;
      }
    }
    if (const [
      "id",
      "gatePassId",
      "gate_pass_id",
      "studentId",
      "student_id",
    ].any(map.containsKey)) {
      return [map];
    }
    return [];
  }

  String _readString(Map<dynamic, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return "";
  }

  String _studentValue(Map<String, dynamic> student, List<String> keys) =>
      _readString(student, keys);

  String _optionName(Map<String, dynamic> option, String kind) {
    if (kind == "course") {
      return _readString(option, const [
        "name",
        "courseName",
        "course_name",
        "label",
      ]);
    }
    return _readString(option, const [
      "name",
      "className",
      "class_name",
      "label",
    ]);
  }

  String _optionId(Map<String, dynamic> option, String kind) {
    if (kind == "course") {
      return _readString(option, const ["id", "courseId", "course_id"]);
    }
    return _readString(option, const ["id", "classId", "class_id"]);
  }

  Map<String, dynamic>? _findById(
    Iterable<Map<String, dynamic>> options,
    String id,
  ) {
    if (id.isEmpty) return null;
    for (final option in options) {
      if (_optionId(option, "course") == id ||
          _optionId(option, "class") == id) {
        return option;
      }
    }
    return null;
  }

  String _findIdByName(
    Iterable<Map<String, dynamic>> options,
    String name,
    String kind,
  ) {
    final normalizedName = _normalize(name);
    for (final option in options) {
      if (_normalize(_optionName(option, kind)) == normalizedName) {
        return _optionId(option, kind);
      }
    }
    return "";
  }

  String _normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r"[^a-z0-9]"), "");

  List<Map<String, dynamic>> _includeCurrentOption(
    List<Map<String, dynamic>> options,
    String id,
    String name,
    String kind,
  ) {
    if (id.isEmpty || name.isEmpty) return options;
    if (options.any((option) => _optionId(option, kind) == id)) return options;
    return [
      ...options,
      {"id": id, "name": name}
    ];
  }

  String _formatDate(DateTime? date) =>
      date == null ? "" : DateFormat("yyyy-MM-dd").format(date);

  DateTime? _parseDate(String value) {
    if (value.isEmpty) return null;
    return DateTime.tryParse(value) ?? DateFormat("dd-MM-yyyy").tryParse(value);
  }

  String _passReason(GatePassIssueModel pass) => pass.otherReason.isEmpty
      ? pass.reason
      : "${pass.reason}: ${pass.otherReason}";
}
