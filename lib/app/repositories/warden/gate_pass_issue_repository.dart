import 'package:dio/dio.dart';
import 'package:my_new_app/app/services/api_service.dart';
import 'package:my_new_app/app/services/endpoints.dart';

class GatePassIssueRepository {
  Future<Response?> getNextGatePassNumber() async {
    return await ApiService.get(
      EndPoints.nextGatePassNumber,
      rethrowErrors: true,
    );
  }

  Future<Response?> getGatePasses() async {
    return await ApiService.get(
      EndPoints.gatePassIssue,
      rethrowErrors: true,
    );
  }

  Future<Response?> getGatePass(String gatePassId) async {
    return await ApiService.get(
      "${EndPoints.gatePassIssue}/${Uri.encodeComponent(gatePassId)}",
      rethrowErrors: true,
    );
  }

  Future<Response?> createGatePass(Map<String, dynamic> body) async {
    return await ApiService.post(EndPoints.gatePassIssue, body);
  }

  Future<Response?> updateGatePass(
    String gatePassId,
    Map<String, dynamic> body,
  ) async {
    return await ApiService.put(
      "${EndPoints.gatePassIssue}/${Uri.encodeComponent(gatePassId)}",
      body,
    );
  }

  Future<Response?> markGatePassPrinted(String gatePassId) async {
    return await ApiService.patch(
      "${EndPoints.gatePassIssue}/${Uri.encodeComponent(gatePassId)}/print",
    );
  }

  Future<Response?> approveGatePass(String gatePassId) async {
    return await ApiService.patch(
      "${EndPoints.gatePassIssue}/${Uri.encodeComponent(gatePassId)}"
      "/education-approve",
    );
  }

  Future<Response?> archiveGatePass(String gatePassId) async {
    return await ApiService.delete(
      "${EndPoints.gatePassIssue}/${Uri.encodeComponent(gatePassId)}",
    );
  }

  Future<Response?> getCourses() async {
    return await ApiService.get(
      EndPoints.masjidAttendanceCourses,
      rethrowErrors: true,
    );
  }

  Future<Response?> getClasses(String courseId) async {
    return await ApiService.get(
      "${EndPoints.masjidAttendanceClassesByCourse}/"
      "${Uri.encodeComponent(courseId)}"
      "?_t=${DateTime.now().millisecondsSinceEpoch}",
      headers: const {
        "Cache-Control": "no-cache",
        "Pragma": "no-cache",
      },
      rethrowErrors: true,
    );
  }

  Future<Response?> getHostelBlocks() async {
    return await ApiService.get(
      EndPoints.hostelblocksstructure,
      rethrowErrors: true,
    );
  }

  Future<Response?> getFloorStudents({
    required String buildingId,
    required String floorId,
    required String courseId,
    required String classId,
  }) async {
    return await ApiService.get(
      EndPoints.hostelFloorStudents,
      headers: const {
        "Cache-Control": "no-cache",
        "Pragma": "no-cache",
      },
      queryParameters: {
        "buildingId": buildingId,
        "floorId": floorId,
        "courseId": courseId,
        "classId": classId,
        "_t": DateTime.now().millisecondsSinceEpoch,
      },
      rethrowErrors: true,
    );
  }
}
