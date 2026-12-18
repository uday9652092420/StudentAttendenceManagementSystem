import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_new_app/app/controllers/kitchen/kitchen_dashboard_controller.dart';
import 'package:my_new_app/app/repositories/kitchen/kitchen_repository.dart';

class _FakeKitchenRepository extends KitchenRepository {
  final List<Map<String, dynamic>> savedBodies = [];
  List<Map<String, dynamic>> forecastRows = [];
  String? requestedMealType;
  String? requestedMealDate;
  bool rejectStudentsRequest = false;
  bool rejectForecastRequest = false;

  @override
  Future<Response?> getStudents({
    required String mealType,
    required String mealDate,
  }) async {
    requestedMealType = mealType;
    requestedMealDate = mealDate;
    if (rejectStudentsRequest) {
      final request = RequestOptions(path: "/kitchen-meal-forecast/students");
      throw DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 403,
          data: {"message": "This screen is disabled for this account"},
        ),
      );
    }

    return Response(
      requestOptions: RequestOptions(
        path: "/kitchen-meal-forecast/students",
      ),
      statusCode: 200,
      data: {
        "success": true,
        "count": 2,
        "data": [
          {
            "id": "student-1",
            "studentId": "student-1",
            "studentCode": "R-001",
            "rollNo": "R-001",
            "studentName": "Student One",
          },
          {
            "id": "student-2",
            "student_id": "student-2",
            "student_code": "R-002",
            "student_name": "Student Two",
          },
        ],
      },
    );
  }

  @override
  Future<Response?> saveMealAttendance(Map<String, dynamic> body) async {
    savedBodies.add(body);
    return Response(
      requestOptions: RequestOptions(path: "/kitchen-meal-forecast/check-in"),
      statusCode: 201,
      data: {"success": true},
    );
  }

  @override
  Future<Response?> getDashboard() async {
    return Response(
      requestOptions: RequestOptions(path: "/kitchen-meal-forecast/dashboard"),
      statusCode: 200,
      data: {
        "success": true,
        "counts": {"breakfast": 0, "lunch": 0, "dinner": 0},
        "recentScans": [],
      },
    );
  }

  @override
  Future<Response?> getMealForecast({
    required String mealType,
    required String mealDate,
  }) async {
    if (rejectForecastRequest) {
      final request = RequestOptions(
        path: "/kitchen-meal-forecast/forecast",
      );
      throw DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 403,
          data: {"message": "Kitchen role is not authorized"},
        ),
      );
    }

    return Response(
      requestOptions: RequestOptions(
        path: "/kitchen-meal-forecast/forecast",
      ),
      statusCode: 200,
      data: {
        "success": true,
        "count": forecastRows.length,
        "students": forecastRows,
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final toastMessages = <String>[];

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel("PonnamKarthik/fluttertoast"),
      (call) async {
        final arguments = call.arguments;
        if (arguments is Map && arguments["msg"] is String) {
          toastMessages.add(arguments["msg"] as String);
        }
        return null;
      },
    );
    toastMessages.clear();
  });

  test("loads students and saves each consumed status", () async {
    final repository = _FakeKitchenRepository();
    final controller = KitchenDashboardController(repository: repository);

    await controller.loadStudents();

    expect(controller.loadedStudents, hasLength(2));
    expect(controller.loadedStudents.first.rollNo, "R-001");
    expect(repository.requestedMealType, "lunch");
    expect(
        repository.requestedMealDate, matches(RegExp(r"^\d{4}-\d{2}-\d{2}$")));

    controller.toggleConsumed(controller.loadedStudents.first, true);
    await controller.saveStudentStatuses();

    expect(
      repository.savedBodies.map((body) => body["consumed"]),
      [true, false],
    );
    expect(
        controller.loadedStudents.every((student) => student.isSaved), isTrue);
  });

  test("handles forecast authorization errors without leaking an exception",
      () async {
    final controller = KitchenDashboardController(
      repository: _FakeKitchenRepository()..rejectForecastRequest = true,
    );

    await expectLater(controller.loadMealForecast(), completes);
    expect(controller.isForecastLoading.value, isFalse);
    expect(controller.forecastStudents, isEmpty);
  });

  test("shows the backend reason for roster authorization errors", () async {
    final controller = KitchenDashboardController(
      repository: _FakeKitchenRepository()..rejectStudentsRequest = true,
    );

    await controller.loadStudents();

    expect(toastMessages.single, contains("This screen is disabled"));
    expect(toastMessages.single, contains("HTTP 403"));
    expect(toastMessages.single, isNot(contains("DioException")));
    expect(controller.isStudentsLoading.value, isFalse);
  });

  test("saves consumed status directly from a forecast student", () async {
    final repository = _FakeKitchenRepository()
      ..forecastRows = [
        {
          "student_id": "student-3",
          "student_code": "R-003",
          "student_name": "Student Three",
          "course_name": "Course",
          "class_name": "Class",
        },
      ];
    final controller = KitchenDashboardController(repository: repository);
    await controller.loadMealForecast();

    final student = controller.forecastStudents.single;
    await controller.updateForecastStudentStatus(student, true);
    await controller.updateForecastStudentStatus(student, false);

    expect(
      repository.savedBodies.map((body) => body["studentId"]),
      ["student-3", "student-3"],
    );
    expect(
      repository.savedBodies.map((body) => body["studentCode"]),
      ["R-003", "R-003"],
    );
    expect(
      repository.savedBodies.map((body) => body["mealType"]),
      ["lunch", "lunch"],
    );
    expect(
      repository.savedBodies.map((body) => body["consumed"]),
      [true, false],
    );
    expect(student.hasSavedStatus, isTrue);
    expect(student.consumed, isFalse);
  });
}
