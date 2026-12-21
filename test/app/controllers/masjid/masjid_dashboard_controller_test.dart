import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_new_app/app/controllers/masjid/masjid_dashboard_controller.dart';
import 'package:my_new_app/app/repositories/masjidattendance/masjid_attendance_repository.dart';

void main() {
  test('loads courses, classes, and the selected class roster', () async {
    final repository = _FakeMasjidRepository();
    final controller = MasjidDashboardController(repository: repository);

    await controller.loadCourses();

    expect(controller.courses.map((course) => course.name), ['Course A']);
    expect(controller.classes.map((classOption) => classOption.name), [
      'Class A',
    ]);
    expect(controller.students.map((student) => student.studentName), [
      'Student A',
    ]);
    expect(repository.requestedCourseIds, ['course-1']);
    expect(repository.requestedClassIds, ['class-1']);
  });

  test('returns from saved details and allows taking another class attendance',
      () async {
    final controller = MasjidDashboardController(
      repository: _ExistingAttendanceRepository(),
    );

    await controller.loadCourses();

    expect(controller.attendanceTaken.value, isTrue);
    expect(controller.showSavedAttendanceSummary.value, isTrue);

    controller.returnToAttendance();

    expect(controller.attendanceTaken.value, isTrue);
    expect(controller.showSavedAttendanceSummary.value, isFalse);

    await controller.selectClass('class-2');

    expect(controller.attendanceTaken.value, isFalse);
    expect(controller.showSavedAttendanceSummary.value, isFalse);
    expect(controller.students, hasLength(1));
  });
}

Response<dynamic> _response(dynamic data) {
  return Response<dynamic>(
    requestOptions: RequestOptions(path: ''),
    data: data,
    statusCode: 200,
  );
}

class _FakeMasjidRepository extends MasjidRepository {
  final requestedCourseIds = <String>[];
  final requestedClassIds = <String>[];

  @override
  Future<Response?> getCourses() async => _response([
        {'id': 'course-1', 'name': 'Course A'},
      ]);

  @override
  Future<Response?> getClasses(String courseId) async {
    requestedCourseIds.add(courseId);
    return _response([
      {'id': 'class-1', 'name': 'Class A'},
    ]);
  }

  @override
  @override
  Future<Response?> loadMasjidAttendance({
    required String date,
    required String prayerType,
    required String classId,
  }) async {
    requestedClassIds.add(classId);
    return _response({
      'success': true,
      'data': {
        'students': [
          {
            'studentId': 'student-1',
            'studentName': 'Student A',
          },
        ],
      },
    });
  }

  @override
  Future<Response?> getAttendanceSessions() async => _response([]);
}

class _ExistingAttendanceRepository extends _FakeMasjidRepository {
  @override
  Future<Response?> getClasses(String courseId) async => _response([
        {'id': 'class-1', 'name': 'Class A'},
        {'id': 'class-2', 'name': 'Class B'},
      ]);

  @override
  Future<Response?> loadMasjidAttendance({
    required String date,
    required String prayerType,
    required String classId,
  }) async {
    if (classId == 'class-1') {
      return _response({
        'data': {
          'attendanceTaken': true,
          'sessionId': 'session-1',
          'students': [
            {
              'studentId': 'student-1',
              'studentName': 'Student A',
            },
          ],
        },
      });
    }

    return _response({
      'data': {
        'students': [
          {
            'studentId': 'student-1',
            'studentName': 'Student A',
          },
        ],
      },
    });
  }

  @override
  Future<Response?> getAttendanceSession(String sessionId) async => _response({
        'data': {
          'attendanceDate': DateTime.now().toIso8601String(),
          'students': [
            {
              'studentId': 'student-1',
              'studentName': 'Student A',
              'attendanceStatus': 'Present',
            },
          ],
        },
      });
}
