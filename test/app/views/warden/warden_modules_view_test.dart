import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:my_new_app/app/routes/app_routes.dart';
import 'package:my_new_app/app/controllers/warden/gate_pass_issue_controller.dart';
import 'package:my_new_app/app/views/warden/warden_gate_pass_create_view.dart';
import 'package:my_new_app/app/views/warden/warden_gate_pass_dashboard_view.dart';
import 'package:my_new_app/app/views/warden/warden_modules_view.dart';
import 'package:my_new_app/app/repositories/warden/gate_pass_issue_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:dio/dio.dart';

void main() {
  testWidgets('Hostel Attendance opens the existing Warden dashboard', (
    tester,
  ) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(
            name: Routes.WARDEN_ATTENDANCE,
            page: () => const Scaffold(body: Text('Floor-wise attendance')),
          ),
        ],
        home: const WardenModulesView(),
      ),
    );

    expect(find.text('Gate Pass Issue'), findsOneWidget);
    await tester.tap(find.text('Hostel Attendance'));
    await tester.pumpAndSettle();

    expect(find.text('Floor-wise attendance'), findsOneWidget);
  });

  testWidgets('Gate Pass Issue opens its dashboard and creation screen', (
    tester,
  ) async {
    Get.reset();
    _setMobileViewport(tester);
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsHelper.init();
    Get.put(
      GatePassIssueController(repository: _FakeGatePassIssueRepository()),
    );
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(
            name: Routes.wardenGatePassDashboard,
            page: () => const WardenGatePassDashboardView(),
          ),
          GetPage(
            name: Routes.wardenGatePassCreate,
            page: () => const WardenGatePassCreateView(),
          ),
        ],
        home: const WardenModulesView(),
      ),
    );

    await tester.tap(find.text('Gate Pass Issue'));
    await tester.pumpAndSettle();
    expect(find.text('No records yet.'), findsOneWidget);
    expect(find.text('Create Gate Pass'), findsOneWidget);

    for (final label in ['Create Gate Pass', 'Apply Filters']) {
      final buttonFinder = find.widgetWithText(FilledButton, label);
      final button = tester.widget<FilledButton>(buttonFinder);
      expect(button.style!.backgroundColor!.resolve({}), Colors.blue);
      expect(
        (button.style!.shape!.resolve({}) as RoundedRectangleBorder)
            .borderRadius,
        BorderRadius.circular(8),
      );
    }

    await tester.tap(find.text('Create Gate Pass').first);
    await tester.pumpAndSettle();
    expect(find.text('Student Name'), findsOneWidget);
    expect(find.text('Reason'), findsOneWidget);
    expect(find.text('Time Duration'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Print'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);

    final formButtons = tester.widgetList<FilledButton>(
      find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    expect(formButtons, isNotEmpty);
    for (final button in formButtons) {
      expect(button.style!.backgroundColor!.resolve({}), Colors.blue);
      expect(button.style!.foregroundColor!.resolve({}), Colors.white);
      expect(
        (button.style!.shape!.resolve({}) as RoundedRectangleBorder)
            .borderRadius,
        BorderRadius.circular(8),
      );
    }
    await tester.pumpWidget(const SizedBox.shrink());
    Get.reset();
  });
}

void _setMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Response<dynamic> _response(dynamic data, {int statusCode = 200}) {
  return Response<dynamic>(
    requestOptions: RequestOptions(path: ''),
    data: data,
    statusCode: statusCode,
  );
}

class _FakeGatePassIssueRepository extends GatePassIssueRepository {
  @override
  Future<Response?> getGatePasses() async => _response([]);

  @override
  Future<Response?> getCourses() async => _response([
        {'id': 'course-1', 'name': 'Hifz'},
      ]);

  @override
  Future<Response?> getHostelBlocks() async => _response([
        {
          'id': 'building-1',
          'floors': [
            {'id': 'floor-1'},
          ],
        },
      ]);

  @override
  Future<Response?> getFloorStudents({
    required String buildingId,
    required String floorId,
    required String courseId,
    required String classId,
  }) async =>
      _response([
        {
          'hostelAdmissionId': 'admission-1',
          'studentId': 'student-1',
          'studentName': 'Test Student',
          'roomNo': 'G1',
          'courseId': 'course-1',
          'courseName': 'Hifz',
          'classId': 'class-1',
          'className': 'Class 1',
        },
      ]);

  @override
  Future<Response?> getNextGatePassNumber() async =>
      _response({'gatePassNo': 'GP-0001'});

  @override
  Future<Response?> getClasses(String courseId) async => _response([
        {'id': 'class-1', 'name': 'Class 1'},
      ]);
}
