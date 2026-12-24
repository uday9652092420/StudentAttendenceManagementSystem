import 'package:dio/dio.dart';
import 'package:my_new_app/app/services/api_service.dart';
import 'package:my_new_app/app/services/endpoints.dart';

class WardenRepository {
  Future<Response?> getBlocksStructure({bool rethrowErrors = false}) async {
    return await ApiService.get(
      EndPoints.hostelblocksstructure,
      rethrowErrors: rethrowErrors,
    );
  }

  Future<Response?> getFloorAttendanceSummary({
    required String buildingId,
    required String floorId,
    required String date,
  }) async {
    return await ApiService.get(
      EndPoints.hostelFloorAttendance,
      queryParameters: {
        "buildingId": buildingId,
        "floorId": floorId,
        "date": date,
      },
    );
  }

  Future<Response?> getFloorAttendance({
    required String buildingId,
    required String floorId,
    required String date,
  }) async {
    return await ApiService.get(
      EndPoints.hostelFloorAttendance,
      queryParameters: {
        "buildingId": buildingId,
        "floorId": floorId,
        "date": date,
      },
    );
  }

  Future<Response?> getFloorStudents({
    required String buildingId,
    required String floorId,
    String? courseId,
    String? classId,
  }) async {
    return await ApiService.get(
      EndPoints.floorwisestudents,
      queryParameters: {
        "buildingId": buildingId,
        "floorId": floorId,
        if (courseId != null && courseId.isNotEmpty) "courseId": courseId,
        if (classId != null && classId.isNotEmpty) "classId": classId,
      },
      rethrowErrors: true,
    );
  }

  Future<Response?> getCourses() async {
    return await ApiService.get(
      EndPoints.masjidAttendanceCourses,
      rethrowErrors: true,
    );
  }

  Future<Response?> getClassesByCourse(String courseId) async {
    return await ApiService.get(
      "${EndPoints.masjidAttendanceClassesByCourse}/$courseId",
      rethrowErrors: true,
    );
  }

  Future<Response<dynamic>?> saveAttendance(Map<String, dynamic> body) async {
    final response = await ApiService.post(
      EndPoints.saveAttendance,
      body,
    );
    return response;
  }

  Future<Response?> submitAttendance(String id) async {
    return await ApiService.patch(
      "${EndPoints.saveAttendance}/${Uri.encodeComponent(id)}/submit",
      body: const <String, dynamic>{},
    );
  }
}
