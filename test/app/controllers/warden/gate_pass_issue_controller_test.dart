import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:my_new_app/app/controllers/warden/gate_pass_issue_controller.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:my_new_app/app/repositories/warden/gate_pass_issue_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({'fullName': 'Test Warden'});
    await SharedPrefsHelper.init();
  });

  test('loads next number and student choices from every hostel floor',
      () async {
    final repository = _FakeGatePassIssueRepository();
    final controller = GatePassIssueController(repository: repository);

    await controller.initializeForm();

    expect(controller.gatePassNo.value, 'GP-0006');
    expect(controller.approvedBy.value, 'Test Warden');
    expect(controller.courses, hasLength(1));
    expect(controller.hostelStudents, isEmpty);

    await controller.selectCourse('course-1');
    expect(controller.classes, hasLength(1));
    await controller.selectClass('class-1');
    expect(controller.hostelStudents, hasLength(2));
    expect(
      repository.studentQueryFilters,
      containsAll([
        {
          'buildingId': 'building-1',
          'floorId': 'floor-1',
          'courseId': 'course-1',
          'classId': 'class-1',
        },
        {
          'buildingId': 'building-1',
          'floorId': 'floor-2',
          'courseId': 'course-1',
          'classId': 'class-1',
        },
      ]),
    );
    expect(controller.roomOptions, hasLength(2));
    controller.selectRoom('101');
    expect(controller.studentOptions, hasLength(1));
    expect(controller.studentName(controller.studentOptions.single), 'Amina');
  });

  test('loads saved gate-pass values for editing', () async {
    final repository = _FakeGatePassIssueRepository(
      existingPass: {
        'id': 'pass-7',
        'gatePassNo': 'GP-0007',
        'hostelAdmissionId': 'admission-1',
        'studentId': 'ST001',
        'studentName': 'Amina',
        'roomNo': '101',
        'courseId': 'course-1',
        'courseName': 'Hifz',
        'classId': 'class-1',
        'className': 'Class 1',
        'reason': 'Medical',
        'outTime': '10:00:00',
        'returnTime': '18:00:00',
        'issueDate': '2026-12-23',
        'fromDate': '2026-12-23',
        'toDate': '2026-12-25',
        'approvalStatus': 'approved',
      },
    );
    final controller = GatePassIssueController(repository: repository);

    await controller.initializeForm(id: 'pass-7');

    expect(repository.loadedGatePassId, 'pass-7');
    expect(controller.isEditing, isTrue);
    expect(controller.gatePassNo.value, 'GP-0007');
    expect(controller.selectedStudentId, 'ST001');
    expect(controller.selectedCourseName.value, 'Hifz');
    expect(controller.selectedClassName.value, 'Class 1');
    expect(controller.selectedRoomNo.value, '101');
    expect(controller.reason.value, 'Medical');
    expect(controller.canPrint, isTrue);
  });
}

Response<dynamic> _response(dynamic data, {int statusCode = 200}) {
  return Response<dynamic>(
    requestOptions: RequestOptions(path: ''),
    data: data,
    statusCode: statusCode,
  );
}

class _FakeGatePassIssueRepository extends GatePassIssueRepository {
  _FakeGatePassIssueRepository({this.existingPass});

  final Map<String, dynamic>? existingPass;
  String? loadedGatePassId;
  final List<Map<String, String>> studentQueryFilters = [];

  @override
  Future<Response?> getNextGatePassNumber() async =>
      _response({'gatePassNo': 'GP-0006'});

  @override
  Future<Response?> getGatePasses() async => _response([]);

  @override
  Future<Response?> getGatePass(String gatePassId) async {
    loadedGatePassId = gatePassId;
    return _response(existingPass);
  }

  @override
  Future<Response?> getCourses() async => _response([
        {'id': 'course-1', 'name': 'Hifz'},
      ]);

  @override
  Future<Response?> getClasses(String courseId) async => _response([
        {'id': 'class-1', 'name': 'Class 1'},
      ]);

  @override
  Future<Response?> getHostelBlocks() async => _response([
        {
          'id': 'building-1',
          'floors': [
            {'id': 'floor-1'},
            {'id': 'floor-2'},
          ],
        },
      ]);

  @override
  Future<Response?> getFloorStudents({
    required String buildingId,
    required String floorId,
    required String courseId,
    required String classId,
  }) async {
    studentQueryFilters.add({
      'buildingId': buildingId,
      'floorId': floorId,
      'courseId': courseId,
      'classId': classId,
    });
    final studentId = floorId == 'floor-1' ? 'ST001' : 'ST002';
    final roomNo = floorId == 'floor-1' ? '101' : '102';
    return _response([
      {
        'hostelAdmissionId':
            floorId == 'floor-1' ? 'admission-1' : 'admission-2',
        'studentId': studentId,
        'studentName': floorId == 'floor-1' ? 'Amina' : 'Bilal',
        'roomNo': roomNo,
        'courseId': 'course-1',
        'courseName': 'Hifz',
        'classId': 'class-1',
        'className': 'Class 1',
      },
    ]);
  }
}
