import 'dart:convert';

import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

import 'package:my_new_app/app/helpers/flutter_toast.dart';
import 'package:my_new_app/app/repositories/teacherstundentattendance/attendance_repository.dart';
import 'package:my_new_app/app/routes/app_routes.dart';

class DashboardController extends GetxController {
  final AttendanceRepository repository = AttendanceRepository();
  String? _pendingCheckInQrCode;
  String? _pendingCheckInRequestId;
  bool _isCheckingIn = false;

  String _getCheckInRequestId(String qrData) {
    if (_pendingCheckInQrCode != qrData || _pendingCheckInRequestId == null) {
      _pendingCheckInQrCode = qrData;
      _pendingCheckInRequestId =
          "checkin-${DateTime.now().microsecondsSinceEpoch}";
    }

    return _pendingCheckInRequestId!;
  }

  Future<void> retryCheckIn(String qrData) async {
    final normalizedQrData = qrData.trim();
    if (normalizedQrData.isEmpty) {
      errorToast("Classroom QR information is missing.".tr);
      return;
    }
    _pendingCheckInQrCode = normalizedQrData;
    _pendingCheckInRequestId = null;
    await handleScannedData(normalizedQrData);
  }

  String? _readBackendCode(dynamic body) {
    if (body is Map) {
      final code = body["code"];
      if (code != null && code.toString().trim().isNotEmpty) {
        return code.toString().trim();
      }
      for (final key in ["data", "errors"]) {
        final nestedCode = _readBackendCode(body[key]);
        if (nestedCode != null) return nestedCode;
      }
    }
    return null;
  }

  String _readBackendMessage(dynamic body, String fallback) {
    final code = _readBackendCode(body);
    const codeMessages = {
      "STAFF_LINK_NOT_FOUND":
          "This user is not linked to an active teacher. Contact your administrator.",
      "PUBLISHED_PERIOD_NOT_FOUND":
          "No published timetable period is active right now.",
      "TEACHER_NOT_ASSIGNED":
          "You are not assigned to the active timetable period.",
      "PERIOD_ENDED": "The active period has ended. The QR scan was too late.",
      "CLASSROOM_SESSION_OPEN":
          "The previous teacher has not checked out of this classroom.",
    };
    if (code != null && codeMessages.containsKey(code)) {
      return "$code: ${codeMessages[code]}";
    }

    if (body is String && body.trim().isNotEmpty) {
      return body.trim();
    }

    if (body is Map) {
      if (code != null) {
        final codeMessage = body["message"] ?? body["error"] ?? body["detail"];
        return codeMessage == null || codeMessage.toString().trim().isEmpty
            ? code
            : "$code: ${codeMessage.toString()}";
      }
      for (final key in ["message", "error", "detail"]) {
        final message = body[key];
        if (message is String && message.trim().isNotEmpty) {
          return message;
        }
      }

      for (final key in ["data", "errors"]) {
        final nestedMessage = _readBackendMessage(body[key], "");
        if (nestedMessage.isNotEmpty) {
          return nestedMessage;
        }
      }
    }

    return fallback;
  }

  bool _hasSavedAttendance(dynamic value) {
    if (value is Map) {
      if (value["attendanceSaved"] == true ||
          value["saved"] == true ||
          (value["studentAttendance"] is List &&
              (value["studentAttendance"] as List).isNotEmpty) ||
          (value["savedStudentAttendance"] is List &&
              (value["savedStudentAttendance"] as List).isNotEmpty)) {
        return true;
      }
      return value.values.any(_hasSavedAttendance);
    }
    if (value is List) return value.any(_hasSavedAttendance);
    return false;
  }

  Future<void> handleScannedData(String qrData) async {
    if (_isCheckingIn) return;
    _isCheckingIn = true;
    print("QR SCANNED");
    try {
      final decoded = jsonDecode(qrData);
      final data = decoded is Map ? Map<String, dynamic>.from(decoded) : {};
      final classroomId = (data["classroomId"] ??
                  data["classroom_id"] ??
                  data["id"])
              ?.toString()
              .trim() ??
          "";

      await _checkInTeacher(qrData, classroomId);
    } catch (e) {
      // Some classroom QR codes contain the classroom ID as plain text.
      final classroomId = qrData.trim();
      if (classroomId.isNotEmpty) {
        await _checkInTeacher(qrData, classroomId);
      } else {
        print("QR ERROR => $e");
        errorToast("Invalid QR Code".tr);
      }
    } finally {
      _isCheckingIn = false;
    }
  }

  Future<void> _checkInTeacher(String qrData, String classroomId) async {
    final requestId = _getCheckInRequestId(qrData);
    try {
      final checkInResponse = await repository.checkInStaffAttendance(
        qrData: qrData,
        classroomId: classroomId,
        requestId: requestId,
      );
      final checkInBody = checkInResponse?.data;

      if (checkInResponse?.statusCode == 409 &&
          _readBackendCode(checkInBody) == "CLASSROOM_SESSION_OPEN") {
        _openBlockedCheckIn(
          qrData,
          classroomId,
          Map<String, dynamic>.from(checkInBody as Map),
        );
        return;
      }
      if (checkInResponse == null ||
          checkInResponse.statusCode == null ||
          checkInResponse.statusCode! < 200 ||
          checkInResponse.statusCode! >= 300 ||
          checkInBody is! Map ||
          checkInBody["success"] == false) {
        errorToast(
          _readBackendMessage(checkInBody, "Unable to record teacher check-in"),
        );
        return;
      }

      final session = _unwrapMap(checkInBody["data"] ?? checkInBody);
      final sessionId = session["sessionId"]?.toString() ?? "";
      if (sessionId.isEmpty) {
        errorToast("Check-in response did not include a session ID.".tr);
        return;
      }

      final currentResponse = await repository.getCurrentStaffAttendanceSession(
        rethrowErrors: true,
      );
      final currentBody = currentResponse?.data;
      if (currentResponse?.statusCode != 200 ||
          (currentBody is Map && currentBody["success"] == false)) {
        errorToast(
          _readBackendMessage(
            currentBody,
            "Unable to load the current attendance session.",
          ),
        );
        return;
      }
      final currentSession = _unwrapMap(currentBody);
      final activeSessionId =
          currentSession["sessionId"]?.toString().trim() ?? "";
      if (activeSessionId.isNotEmpty) {
        session.addAll(currentSession);
      }
      final resolvedSessionId =
          activeSessionId.isNotEmpty ? activeSessionId : sessionId;

      final alreadyCheckedIn = session["alreadyCheckedIn"] == true;
      final missingCheckout = session["missingCheckout"] == true;
      final restoreSession = alreadyCheckedIn || missingCheckout;
      final studentsResponse =
          await repository.getStaffAttendanceSessionStudents(
        sessionId: resolvedSessionId,
      );
      final sessionStudentsBody = studentsResponse?.data;
      if (studentsResponse?.statusCode != 200 ||
          (sessionStudentsBody is Map &&
              sessionStudentsBody["success"] == false)) {
        errorToast(
          _readBackendMessage(
            sessionStudentsBody,
            "Unable to load teacher session attendance context.",
          ),
        );
        return;
      }
      final studentAttendanceSaved = _hasSavedAttendance(sessionStudentsBody);

      final scheduleItemId = _readScheduleItemId(session["currentPeriod"]) ??
          session["initialScheduleItemId"]?.toString() ??
          _readScheduleItemId(session["periods"]) ??
          _readScheduleItemId(sessionStudentsBody) ??
          "";
      if (!studentAttendanceSaved && scheduleItemId.isEmpty) {
        errorToast("Timetable schedule item not found for this session.".tr);
        return;
      }

      _pendingCheckInQrCode = null;
      _pendingCheckInRequestId = null;
      if (!restoreSession) successToast("Successfully Scanned".tr);
      Get.toNamed(
        studentAttendanceSaved
            ? Routes.staffAttendanceSession
            : Routes.studentAttendance,
        arguments: {
          "classroomId": classroomId,
          "sessionId": resolvedSessionId,
          "timetableScheduleItemId": scheduleItemId,
          "missingCheckout": missingCheckout,
          "studentAttendanceSaved": studentAttendanceSaved,
          "sessionInfo": session,
          if (sessionStudentsBody != null)
            "sessionStudentsContext": sessionStudentsBody,
        },
      );
    } on dio.DioException catch (error) {
      final errorBody = error.response?.data;
      if (error.response?.statusCode == 409 &&
          _readBackendCode(errorBody) == "CLASSROOM_SESSION_OPEN") {
        _openBlockedCheckIn(
          qrData,
          classroomId,
          Map<String, dynamic>.from(errorBody as Map),
        );
        return;
      }
      errorToast(
        _readBackendMessage(
          errorBody,
          error.message ?? "Unable to record teacher check-in",
        ),
      );
    } catch (error) {
      errorToast(
          _readBackendMessage(error, "Unable to record teacher check-in"));
    }
  }

  Map<String, dynamic> _unwrapMap(dynamic value) {
    if (value is! Map) return {};
    dynamic current = value;
    for (var depth = 0; depth < 3; depth++) {
      if (current is Map && current["data"] is Map) {
        current = current["data"];
      } else if (current is Map && current["session"] is Map) {
        current = current["session"];
      } else {
        break;
      }
    }
    return current is Map ? Map<String, dynamic>.from(current) : {};
  }

  String? _readScheduleItemId(dynamic value) {
    if (value is List) {
      for (final period in value) {
        if (period is Map &&
            (period["isCurrent"] == true ||
                period["active"] == true ||
                period["status"]?.toString().toUpperCase() == "ACTIVE")) {
          final id = period["timetableScheduleItemId"] ??
              period["timetable_schedule_item_id"] ??
              period["id"];
          if (id != null && id.toString().trim().isNotEmpty) {
            return id.toString();
          }
        }
      }
      return null;
    }
    final data = _unwrapMap(value);
    final direct = data["timetableScheduleItemId"] ??
        data["timetable_schedule_item_id"] ??
        data["initialScheduleItemId"];
    if (direct != null && direct.toString().trim().isNotEmpty) {
      return direct.toString();
    }
    final currentPeriod = data["currentPeriod"];
    if (currentPeriod is Map) {
      final id = currentPeriod["timetableScheduleItemId"] ??
          currentPeriod["timetable_schedule_item_id"] ??
          currentPeriod["id"];
      if (id != null && id.toString().trim().isNotEmpty) return id.toString();
    }
    final periods = data["periods"];
    if (periods is List) {
      for (final period in periods) {
        if (period is Map &&
            (period["isCurrent"] == true ||
                period["active"] == true ||
                period["status"]?.toString().toUpperCase() == "ACTIVE")) {
          final id = period["timetableScheduleItemId"] ??
              period["timetable_schedule_item_id"] ??
              period["id"];
          if (id != null && id.toString().trim().isNotEmpty) {
            return id.toString();
          }
        }
      }
    }
    return null;
  }

  void _openBlockedCheckIn(
    String qrData,
    String classroomId,
    Map<String, dynamic> response,
  ) {
    final details = Map<String, dynamic>.from(response);
    final code = _readBackendCode(details);
    if (code != null) details.putIfAbsent("code", () => code);
    Get.toNamed(
      Routes.staffAttendanceBlocked,
      arguments: {
        "classroomId": classroomId,
        "qrData": qrData,
        "response": details,
      },
    );
  }

  Future<void> pickQrFromGallery() async {
    try {
      final picker = ImagePicker();

      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (image == null) return;

      final inputImage = InputImage.fromFilePath(image.path);

      final barcodeScanner = BarcodeScanner(
        formats: [BarcodeFormat.qrCode],
      );

      final barcodes = await barcodeScanner.processImage(inputImage);

      await barcodeScanner.close();

      if (barcodes.isEmpty) {
        errorToast("No QR Code found in image".tr);
        return;
      }

      final qrCode = barcodes.first.rawValue;

      if (qrCode == null || qrCode.isEmpty) {
        errorToast("Invalid QR Code".tr);
        return;
      }

      print("QR FROM GALLERY => $qrCode");

      await handleScannedData(qrCode);
    } catch (e) {
      print("QR GALLERY ERROR => $e");

      errorToast("Unable to read QR Code");
    }
  }
}
