import 'package:dio/dio.dart' show DioException;
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:my_new_app/app/repositories/kitchen/kitchen_repository.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart' hide BarcodeFormat;
import 'package:my_new_app/app/helpers/flutter_toast.dart';

import 'package:my_new_app/app/models/kitchen/meal_scan_model.dart';
import 'package:my_new_app/app/models/kitchen/meal_forecast_student_model.dart';
import 'package:my_new_app/app/models/kitchen/kitchen_roster_student_model.dart';

import 'package:my_new_app/app/routes/app_routes.dart';

class KitchenDashboardController extends GetxController {
  KitchenDashboardController({KitchenRepository? repository})
      : repository = repository ?? KitchenRepository();

  /// Loading
  RxBool isLoading = false.obs;

  /// Meal Counts
  RxInt breakfastCount = 0.obs;
  RxInt lunchCount = 0.obs;
  RxInt dinnerCount = 0.obs;

  /// Selected Meal
  RxString selectedMeal = "Lunch".obs;

  final List<String> mealTypes = [
    "Breakfast",
    "Lunch",
    "Dinner",
  ];

  /// Recent Scans
  RxList<MealScanModel> recentScans = <MealScanModel>[].obs;
  RxList<MealForecastStudentModel> forecastStudents =
      <MealForecastStudentModel>[].obs;
  RxBool isForecastLoading = false.obs;
  final RxList<KitchenRosterStudentModel> loadedStudents =
      <KitchenRosterStudentModel>[].obs;
  final RxBool isStudentsLoading = false.obs;
  final RxBool hasLoadedStudents = false.obs;
  final RxBool isSavingStudentStatuses = false.obs;

  /// Scanner
  final MobileScannerController scannerController = MobileScannerController();

  final KitchenRepository repository;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
    loadMealForecast();
  }

  Future<void> loadMealForecast() async {
    isForecastLoading.value = true;
    try {
      final response = await repository.getMealForecast(
        mealType: selectedMeal.value.toLowerCase(),
        mealDate: DateFormat("yyyy-MM-dd").format(DateTime.now()),
      );

      if (response == null) {
        forecastStudents.clear();
        errorToast("Unable to load meal forecast".tr);
        return;
      }
      if (response.statusCode != 200) {
        forecastStudents.clear();
        final message = _responseMessage(response);
        errorToast(
          message == null
              ? "${"Unable to load meal forecast".tr} (HTTP ${response.statusCode})"
              : "$message (HTTP ${response.statusCode})",
        );
        return;
      }

      final dynamic body = response.data;
      final dynamic payload = body is Map && body["data"] is Map
          ? body["data"]
          : body;
      final dynamic rowsPayload = payload is Map && payload["students"] is List
          ? payload["students"]
          : body is Map && body["data"] is List
              ? body["data"]
              : null;
      if (rowsPayload is! List) {
        forecastStudents.clear();
        errorToast("Invalid meal forecast response".tr);
        return;
      }

      final parsedStudents = <MealForecastStudentModel>[];
      for (final row in rowsPayload) {
        if (row is! Map) {
          forecastStudents.clear();
          errorToast("Invalid meal forecast response".tr);
          return;
        }
        parsedStudents.add(
          MealForecastStudentModel.fromJson(
            Map<String, dynamic>.from(row),
          ),
        );
      }
      forecastStudents.assignAll(parsedStudents);
    } on DioException catch (error) {
      forecastStudents.clear();
      errorToast(_dioErrorMessage("Unable to load meal forecast".tr, error));
    } catch (error) {
      forecastStudents.clear();
      errorToast("${"Unable to load meal forecast".tr} $error");
    } finally {
      isForecastLoading.value = false;
    }
  }

  Future<void> changeMeal(String meal) async {
    selectedMeal.value = meal;
    loadedStudents.clear();
    hasLoadedStudents.value = false;
    await loadMealForecast();
  }

  void refreshLocalizedNames() {
    recentScans.refresh();
    forecastStudents.refresh();
    loadedStudents.refresh();
  }

  Future<void> loadStudents() async {
    if (isStudentsLoading.value || isSavingStudentStatuses.value) return;

    isStudentsLoading.value = true;
    try {
      final response = await repository.getStudents(
        mealType: selectedMeal.value.toLowerCase(),
        mealDate: DateFormat("yyyy-MM-dd").format(DateTime.now()),
      );
      if (response == null || response.statusCode != 200) {
        final message = _responseMessage(response);
        errorToast(
          response?.statusCode == null
              ? message ?? "Unable to load students.".tr
              : "${message ?? "Unable to load students.".tr} "
                  "(HTTP ${response!.statusCode})",
        );
        return;
      }

      final rows = _extractStudentRows(response.data);
      if (rows == null) {
        errorToast("Invalid student list response.".tr);
        return;
      }

      final students = <KitchenRosterStudentModel>[];
      for (final row in rows) {
        if (row is! Map) {
          errorToast("Invalid student list response.".tr);
          return;
        }
        final student = KitchenRosterStudentModel.fromJson(
          Map<String, dynamic>.from(row),
        );
        if (student.studentId.isEmpty) {
          errorToast("Student list contains a student without an ID.".tr);
          return;
        }
        students.add(student);
      }

      loadedStudents.assignAll(students);
      hasLoadedStudents.value = true;
      if (students.isEmpty) errorToast("No Students Found".tr);
    } on DioException catch (error) {
      errorToast(_dioErrorMessage("Unable to load students.".tr, error));
    } catch (error) {
      errorToast("${"Unable to load students.".tr} $error");
    } finally {
      isStudentsLoading.value = false;
    }
  }

  void toggleConsumed(KitchenRosterStudentModel student, bool consumed) {
    if (isSavingStudentStatuses.value) return;
    student
      ..consumed = consumed
      ..isSaved = false;
    loadedStudents.refresh();
  }

  Future<void> saveStudentStatuses() async {
    if (isSavingStudentStatuses.value) return;
    final pendingStudents =
        loadedStudents.where((student) => !student.isSaved).toList();
    if (pendingStudents.isEmpty) {
      errorToast("There are no unsaved meal statuses.".tr);
      return;
    }

    isSavingStudentStatuses.value = true;
    var savedCount = 0;
    String? failureMessage;
    final now = DateTime.now();
    try {
      for (final student in pendingStudents) {
        final response = await repository.saveMealAttendance(
          _mealStatusRequestBody(
            studentId: student.studentId,
            studentCode: student.studentCode.isEmpty
                ? student.rollNo
                : student.studentCode,
            studentName: student.studentName,
            courseName: student.courseName,
            className: student.className,
            consumed: student.consumed,
            savedAt: now,
          ),
        );

        final succeeded = response != null &&
            (response.statusCode == 200 || response.statusCode == 201) &&
            !(response.data is Map && response.data["success"] == false);
        if (!succeeded) {
          failureMessage =
              _responseMessage(response) ?? "Unable to save meal status.".tr;
          break;
        }

        student.isSaved = true;
        loadedStudents.refresh();
        savedCount++;
      }
    } catch (error) {
      failureMessage = "${"Unable to save meal status.".tr} $error";
    } finally {
      isSavingStudentStatuses.value = false;
    }

    if (failureMessage == null) {
      successToast("Meal statuses saved.".tr);
    } else {
      errorToast(
        savedCount == 0
            ? failureMessage
            : "$failureMessage ($savedCount of ${pendingStudents.length} saved)",
      );
    }

    if (savedCount > 0) await loadDashboard();
  }

  Future<void> updateForecastStudentStatus(
    MealForecastStudentModel student,
    bool consumed,
  ) async {
    if (student.isSavingStatus ||
        (student.hasSavedStatus && student.consumed == consumed)) {
      return;
    }

    student.isSavingStatus = true;
    forecastStudents.refresh();
    try {
      final response = await repository.saveMealAttendance(
        _mealStatusRequestBody(
          studentId: student.studentId,
          studentCode: student.studentCode.isEmpty
              ? student.displayStudentId
              : student.studentCode,
          studentName: student.studentName,
          courseName: student.courseName,
          className: student.className,
          consumed: consumed,
          savedAt: DateTime.now(),
        ),
      );
      final succeeded = response != null &&
          (response.statusCode == 200 || response.statusCode == 201) &&
          !(response.data is Map && response.data["success"] == false);
      if (!succeeded) {
        errorToast(
          _responseMessage(response) ?? "Unable to save meal status.".tr,
        );
        return;
      }

      student
        ..consumed = consumed
        ..hasSavedStatus = true;
      successToast("Meal status saved.".tr);
      await loadDashboard();
    } on DioException catch (error) {
      errorToast(_dioErrorMessage("Unable to save meal status.".tr, error));
    } catch (error) {
      errorToast("${"Unable to save meal status.".tr} $error");
    } finally {
      student.isSavingStatus = false;
      forecastStudents.refresh();
    }
  }

  Map<String, dynamic> _mealStatusRequestBody({
    required String studentId,
    required String studentCode,
    required String studentName,
    required String courseName,
    required String className,
    required bool consumed,
    required DateTime savedAt,
  }) {
    return {
      "currentDate": DateFormat("yyyy-MM-dd").format(savedAt),
      "currentTime": DateFormat("HH:mm").format(savedAt),
      "studentId": studentId,
      "studentCode": studentCode,
      "studentName": studentName,
      "courseName": courseName,
      "className": className,
      "mealType": selectedMeal.value.toLowerCase(),
      "checkedInBy": "Kitchen Supervisor",
      "source": "mobile",
      "consumed": consumed,
    };
  }

  List<dynamic>? _extractStudentRows(dynamic value, [int depth = 0]) {
    if (depth > 5) return null;
    if (value is List) return value;
    if (value is! Map) return null;

    for (final key in const [
      "data",
      "students",
      "items",
      "results",
      "studentList",
      "student_list",
      "rows",
    ]) {
      if (value.containsKey(key)) {
        final rows = _extractStudentRows(value[key], depth + 1);
        if (rows != null) return rows;
      }
    }

    if (const [
      "studentId",
      "student_id",
      "studentMasterId",
      "student_master_id",
      "id",
    ].any(value.containsKey)) {
      return [value];
    }
    return null;
  }

  String? _responseMessage(dynamic response) {
    final data = response?.data;
    if (data is Map) {
      final message = data["message"] ?? data["error"];
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
    }
    return null;
  }

  String _dioErrorMessage(String fallback, DioException error) {
    final statusCode = error.response?.statusCode;
    final message = _responseMessage(error.response);
    if (statusCode != null) {
      return "${message ?? fallback} (HTTP $statusCode)";
    }

    final details = error.message;
    return details == null || details.trim().isEmpty
        ? fallback
        : "$fallback $details";
  }

  Future<void> loadDashboard() async {
    try {
      isLoading.value = true;

      final response = await repository.getDashboard();

      print(response?.data);

      if (response == null ||
          response.statusCode != 200 ||
          response.data["success"] != true) {
        return;
      }

      final data = response.data;

      final counts = data["counts"];

      breakfastCount.value = int.tryParse(counts["breakfast"].toString()) ?? 0;

      lunchCount.value = int.tryParse(counts["lunch"].toString()) ?? 0;

      dinnerCount.value = int.tryParse(counts["dinner"].toString()) ?? 0;

      recentScans.assignAll(
        (data["recentScans"] as List)
            .map((e) => MealScanModel.fromJson(e))
            .toList(),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Future<void> loadDashboard() async {
  //   await Future.wait([
  //     getMealCounts(),
  //     getRecentScans(),
  //   ]);
  // }

  // /// Today's Meal Counts
  // Future<void> getMealCounts() async {
  //   // final response = await repository.getTodayMealCount();

  //   if (response != null && response.statusCode == 200) {
  //     breakfastCount.value = response.data["breakfast"] ?? 0;
  //     lunchCount.value = response.data["lunch"] ?? 0;
  //     dinnerCount.value = response.data["dinner"] ?? 0;
  //   }
  // }

  // /// Recent Students
  // Future<void> getRecentScans() async {
  //   final response = await repository.getRecentScans();

  //   if (response != null && response.statusCode == 200) {
  //     recentScans.assignAll(
  //       (response.data as List).map((e) => MealScanModel.fromJson(e)).toList(),
  //     );
  //   }
  // }

  Future<void> handleScannedData(String qrCode) async {
    try {
      if (isLoading.value) return;

      isLoading.value = true;

      String studentId = "";

      // QR contains JSON
      if (qrCode.trim().startsWith("{")) {
        final data = jsonDecode(qrCode);

        studentId = data["studentId"]?.toString() ?? "";
      } else {
        // QR contains only ID
        studentId = qrCode.trim();
      }

      if (studentId.isEmpty) {
        errorToast("Invalid QR Code".tr);
        return;
      }

      print("STUDENT ID => $studentId");

      final response = await repository.getStudentByQr(studentId);

      print(response?.data);

      if (response == null || response.statusCode != 200) {
        errorToast("Student not found".tr);
        return;
      }

      if (response.data["success"] != true) {
        errorToast("Student not found".tr);
        return;
      }
      final student = response.data["data"];

      final result = await Get.toNamed(
        Routes.mealCheckin,
        arguments: {
          "studentId": student["studentId"]?.toString() ?? "",
          "studentCode": student["studentCode"]?.toString() ?? "",
          "studentName": student["studentName"]?.toString() ??
              student["student_name"]?.toString() ??
              "",
          "studentNameUrdu": student["studentNameUrdu"]?.toString() ??
              student["student_name_urdu"]?.toString() ??
              "",
          "courseName": student["courseName"] ?? "",
          "className": student["className"] ?? "",
          "meal": selectedMeal.value,
        },
      );

      if (result == true) {
        await loadDashboard();
      }
    } catch (e) {
      print(e);
      errorToast("Unable to load student details".tr);
    } finally {
      isLoading.value = false;
    }
  }

  // Future<void> handleScannedData(String qrCode) async {
  //   print("========== QR SCANNED ==========");
  //   print(qrCode);

  //   if (isLoading.value) return;

  //   isLoading.value = true;

  //   try {
  //     print("Calling student API...");

  //     final studentResponse = await repository.getStudentByQr(qrCode);

  //     print("STATUS = ${studentResponse?.statusCode}");
  //     print("BODY = ${studentResponse?.data}");

  //     if (studentResponse == null) {
  //       print("Response NULL");
  //       return;
  //     }

  //     if (studentResponse.statusCode != 200) {
  //       print("API FAILED");
  //       return;
  //     }

  //     final student = studentResponse.data;

  //     print("Navigating...");

  //     Get.toNamed(
  //       Routes.mealCheckin,
  //       arguments: {
  //         "studentId": student["studentId"].toString(),
  //         "studentName": student["studentName"],
  //         "rollNo": student["rollNo"],
  //         "roomNo": student["roomNo"],
  //         "meal": selectedMeal.value,
  //       },
  //     );

  //     print("Navigation completed");
  //   } catch (e) {
  //     print("ERROR = $e");
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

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
        errorToast("No QR Code Found".tr);
        return;
      }

      final qrCode = barcodes.first.rawValue;

      if (qrCode == null || qrCode.isEmpty) {
        errorToast("Invalid QR Code".tr);
        return;
      }

      print("QR FROM IMAGE");
      print(qrCode);

      await handleScannedData(qrCode);
    } catch (e) {
      print(e);
      errorToast("Unable to read QR Image");
    }
  }

  @override
  void onClose() {
    scannerController.dispose();
    super.onClose();
  }
}
