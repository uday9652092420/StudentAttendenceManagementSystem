import 'package:dio/dio.dart';
import 'package:my_new_app/app/services/api_service.dart';
import 'package:my_new_app/app/services/endpoints.dart';

class AuthRepository {
  // login
  Future<Response> postlogin(requestBody) async {
    return await ApiService.post(EndPoints.apipostlogin, requestBody,
        requireAuthToken: false, headers: const {'X-Client-Type': 'mobile'});
  }

  Future<Response?> getRoleMaster() async {
    return await ApiService.get(
      EndPoints.roleMaster,
      rethrowErrors: true,
    );
  }

  Future<List<String>> getPermittedMenuCodes() async {
    final response = await ApiService.get(
      "menus/module-matrix/all",
      requireAuthToken: true,
      rethrowErrors: true,
    );
    if (response == null || response.statusCode != 200) {
      throw StateError("Unable to load permitted modules.");
    }

    final data = response.data;
    final root = data is Map && data["data"] is List ? data["data"] : data;
    if (root is! List) {
      throw StateError("Invalid permitted modules response.");
    }

    return root
        .whereType<Map>()
        .where(
          (item) => item["isModuleEnabled"] == true && item["read"] == true,
        )
        .map((item) => item["menuCode"]?.toString() ?? "")
        .where((code) => code.trim().isNotEmpty)
        .toSet()
        .toList();
  }

  // Future<void> partnerLogout() async {
  //   await ApiService.post(
  //     EndPoints.apiPostLogout, // ex: partners/logout
  //     {},
  //     requireAuthToken: true,
  //   );
  // }
}
//
