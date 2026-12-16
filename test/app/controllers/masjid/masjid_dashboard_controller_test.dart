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
