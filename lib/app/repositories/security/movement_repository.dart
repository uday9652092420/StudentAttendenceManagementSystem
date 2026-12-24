import 'package:dio/dio.dart';
import 'package:my_new_app/app/services/api_service.dart';
import 'package:my_new_app/app/services/endpoints.dart';

class GatePassRepository {
  Future<Response?> getGatePassByNumber(String gatePassNo) async {
    return await ApiService.get(
      "hostel-in-out-movements/gate-pass/${Uri.encodeComponent(gatePassNo.trim())}",
      requireAuthToken: true,
      rethrowErrors: true,
    );
  }

  Future<Response?> searchGatePasses({
    String? gatePassNo,
    String? studentName,
    String? studentId,
    String? courseName,
    String? className,
  }) async {
    final query = <String, dynamic>{
      if (gatePassNo != null && gatePassNo.trim().isNotEmpty)
        "gatePassNo": gatePassNo.trim(),
      if (studentName != null && studentName.trim().isNotEmpty)
        "studentName": studentName.trim(),
      if (studentId != null && studentId.trim().isNotEmpty)
        "studentId": studentId.trim(),
      if (courseName != null && courseName.trim().isNotEmpty)
        "courseName": courseName.trim(),
      if (className != null && className.trim().isNotEmpty)
        "className": className.trim(),
    };

    return await ApiService.get(
      EndPoints.searchGatePasses,
      queryParameters: query,
      requireAuthToken: true,
      rethrowErrors: true,
    );
  }

  /// GET GATE PASS DETAILS BY QR
  Future<Response?> getGatePassDetails(
    String gatePassId,
  ) async {
    final response = await ApiService.get(
      "${EndPoints.getGatePassDetails}$gatePassId",
      requireAuthToken: true,
    );

    return response;
  }

  /// CREATE OUT MOVEMENT
  Future<Response?> saveMovement(
    Map<String, dynamic> body,
  ) async {
    return await ApiService.post(
      EndPoints.saveMovement,
      body,
      requireAuthToken: true,
    );
  }

  /// GET EXISTING MOVEMENT BY MOVEMENT ID
  Future<Response?> getMovementDetails(
    String movementId,
  ) async {
    return await ApiService.get(
      "${EndPoints.updateMovement}/$movementId",
      requireAuthToken: true,
    );
  }

  /// GET MOVEMENT BY GATE PASS ID
  Future<Response?> getMovementByGatePass(
    String gatePassId,
  ) async {
    return await ApiService.get(
      "${EndPoints.getGatePassDetails}$gatePassId",
      requireAuthToken: true,
    );
  }

  /// UPDATE RETURN MOVEMENT
  Future<Response?> updateMovement(
    String movementId,
    Map<String, dynamic> body,
  ) async {
    return await ApiService.put(
      "${EndPoints.updateMovement}/$movementId",
      body,
      requireAuthToken: true,
    );
  }
}
