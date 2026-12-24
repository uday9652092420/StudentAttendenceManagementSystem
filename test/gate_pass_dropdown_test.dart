import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:my_new_app/app/controllers/warden/gate_pass_issue_controller.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:my_new_app/app/repositories/warden/gate_pass_issue_repository.dart';
import 'package:my_new_app/app/views/warden/warden_gate_pass_create_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends GatePassIssueRepository {
  Response _ok(dynamic data) => Response(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: data,
      );

  @override
  Future<Response> getCourses() async => _ok([
        {'id': 'course', 'name': 'Hifz'}
      ]);

  @override
  Future<Response> getNextGatePassNumber() async => _ok({'gatePassNo': 'GP1'});

  @override
  Future<Response> getHostelBlocks() async => _ok([
        {
          'id': 'building',
          'floors': [
            {'id': 'floor'}
          ]
        }
      ]);

  @override
  Future<Response> getClasses(String courseId) async {
    expect(courseId, 'course');
    return _ok([
      {'id': 'class', 'name': 'Class 1', 'courseName': 'Hifz'}
    ]);
  }

  @override
  Future<Response> getFloorStudents({
    required String buildingId,
    required String floorId,
    required String courseId,
    required String classId,
  }) async {
    expect([buildingId, floorId, courseId, classId],
        ['building', 'floor', 'course', 'class']);
    return _ok([
      {
        'student_id': 'student',
        'student_name': 'Ahmed Khan',
        'room_no': 'Room 101',
        'course_id': courseId,
        'class_id': classId,
      }
    ]);
  }
}

void main() {
  testWidgets('gate pass refreshes classes and rooms after selection',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsHelper.init();
    addTearDown(() => Get.reset());
    final controller =
        Get.put(GatePassIssueController(repository: _Repository()));
    await tester
        .pumpWidget(const GetMaterialApp(home: WardenGatePassCreateView()));
    await tester.pumpAndSettle();
    for (final entry in {
      'course': 'Hifz',
      'class': 'Class 1',
      'room': 'Room 101',
    }.entries) {
      final field = find.byKey(ValueKey('gate-pass-${entry.key}-'));
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.tap(find.text(entry.value).last);
      await tester.pumpAndSettle();
    }
    expect(controller.selectedRoomNo.value, 'Room 101');
    expect(controller.studentOptions.single['student_id'], 'student');
  });
}
