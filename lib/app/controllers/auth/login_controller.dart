import 'dart:async';

import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:my_new_app/app/helpers/flutter_toast.dart';
import 'package:my_new_app/app/helpers/role_module_helper.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:my_new_app/app/models/dashboard/login_model.dart';
import 'package:my_new_app/app/repositories/auth_repository.dart';
import 'package:my_new_app/app/services/api_service.dart';
import '../../routes/app_routes.dart';

class LoginController extends GetxController {
  String username = "";
  String password = "";

  final AuthRepository authRepository = AuthRepository();
  final RxBool isLoading = false.obs;
  final RxBool isPasswordVisible = false.obs;

  void updateUsername(String value) {
    username = value;
  }

  void updatePassword(String value) {
    password = value;
  }

  void clearCredentials() {
    username = "";
    password = "";
    isPasswordVisible.value = false;
  }

  Future<void> login() async {
    final usernameValue = username.trim();
    final passwordValue = password.trim();
    if (usernameValue.isEmpty || passwordValue.isEmpty) {
      errorToast("Please enter username and password".tr);
      return;
    }

    await _submitLogin(
      LoginModel(username: usernameValue, password: passwordValue),
    );
  }

  Future<void> selectRole(String roleId, String roleName) async {
    final usernameValue = username.trim();
    final passwordValue = password.trim();
    if (usernameValue.isEmpty ||
        passwordValue.isEmpty ||
        roleId.trim().isEmpty) {
      errorToast("Unable to continue. Please sign in again.".tr);
      return;
    }

    await _submitLogin(
      LoginModel(
        username: usernameValue,
        password: passwordValue,
        roleId: roleId,
      ),
      selectedRoleName: roleName,
      selectedRoleId: roleId,
    );
  }

  Future<void> _submitLogin(
    LoginModel request, {
    String? selectedRoleName,
    String? selectedRoleId,
  }) async {
    if (isLoading.value) return;
    try {
      isLoading.value = true;
      await _clearSessionState();
      final response = await authRepository
          .postlogin(request.toJson())
          .timeout(const Duration(seconds: 20));
      final body = _unwrapResponse(response.data);

      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300 ||
          (body is Map && body["success"] == false)) {
        errorToast(_readError(body, "Invalid Username or Password".tr));
        return;
      }

      if (selectedRoleName == null &&
          body is Map &&
          body["roleSelectionRequired"] == true) {
        final roles = body["availableRoles"];
        if (roles is! List || roles.isEmpty) {
          errorToast("No roles are available for this account.".tr);
          return;
        }
        final availableRoles = roles
            .whereType<Map>()
            .map((role) => Map<String, dynamic>.from(role))
            .where((role) =>
                role["id"] != null &&
                role["id"].toString().trim().isNotEmpty &&
                role["name"] != null &&
                role["name"].toString().trim().isNotEmpty)
            .toList();
        if (availableRoles.isEmpty) {
          errorToast("No valid roles are available for this account.".tr);
          return;
        }

        Get.toNamed(
          Routes.multiRoleUserDashboard,
          arguments: {
            "availableRoles": availableRoles,
            "fullName": body["fullName"]?.toString() ?? "",
          },
        );
        return;
      }

      if (body is! Map) {
        errorToast("Invalid login response from server.".tr);
        return;
      }

      await _saveLogin(
        body,
        selectedRoleName: selectedRoleName,
        selectedRoleId: selectedRoleId,
      );
    } on TimeoutException {
      errorToast(
        "Login request timed out. Please check your connection and try again."
            .tr,
      );
    } on dio.DioException catch (error) {
      errorToast(
        _readError(
          error.response?.data,
          error.message ?? "Unable to sign in.".tr,
        ),
      );
    } catch (error) {
      errorToast(_readError(error, "Unable to sign in.".tr));
    } finally {
      isLoading.value = false;
    }
  }

  dynamic _unwrapResponse(dynamic value) {
    if (value is Map &&
        value["data"] is Map &&
        value["accessToken"] == null &&
        value["token"] == null &&
        value["roleSelectionRequired"] == null) {
      return value["data"];
    }
    return value;
  }

  String _readError(dynamic value, String fallback) {
    final body = _unwrapResponse(value);
    if (body is String && body.trim().isNotEmpty) return body.trim();
    if (body is Map) {
      final code = body["code"]?.toString();
      final message = body["message"] ?? body["error"] ?? body["detail"];
      if (code != null && code.trim().isNotEmpty) {
        return message == null || message.toString().trim().isEmpty
            ? code
            : "$code: ${message.toString()}";
      }
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
      for (final key in ["data", "errors"]) {
        final nested = _readError(body[key], "");
        if (nested.isNotEmpty) return nested;
      }
    }
    return fallback;
  }

  Future<void> _saveLogin(
    Map<dynamic, dynamic> data, {
    String? selectedRoleName,
    String? selectedRoleId,
  }) async {
    final accessToken =
        (data["accessToken"] ?? data["access_token"] ?? data["token"] ?? "")
            .toString()
            .trim();
    if (accessToken.isEmpty) {
      errorToast("Login response did not include an access token.".tr);
      return;
    }

    final roleName =
        (data["roleName"] ?? selectedRoleName ?? "").toString().trim();
    final roleId = (data["roleId"] ??
            data["selectedRoleId"] ??
            data["role_id"] ??
            selectedRoleId)
        ?.toString();
    final orgId = (data["orgId"] ?? data["org_id"] ?? "").toString().trim();
    final tokenVersion = (data["tokenVersion"] ?? data["token_version"] ?? 0);
    final usernameValue = data["username"]?.toString() ?? username.trim();
    final fullName = data["fullName"]?.toString() ?? "";
    final userId = data["id"]?.toString() ?? "";
    final roleNames = data["roleNames"] is List
        ? (data["roleNames"] as List)
            .map((value) => value?.toString().trim() ?? "")
            .where((value) => value.isNotEmpty)
            .toList()
        : <String>[];
    if (roleName.isNotEmpty && !roleNames.contains(roleName)) {
      roleNames.add(roleName);
    }

    await SharedPrefsHelper.setString(
      SharedPrefsHelper.accessToken,
      accessToken,
    );
    await SharedPrefsHelper.setString("username", usernameValue);
    await SharedPrefsHelper.setString("fullName", fullName);
    await SharedPrefsHelper.setString("roleName", roleName);
    await SharedPrefsHelper.setList("roleNames", roleNames);
    await SharedPrefsHelper.setString("orgId", orgId);
    await SharedPrefsHelper.setInt(
      "tokenVersion",
      tokenVersion is num ? tokenVersion.toInt() : 0,
    );
    if (roleId != null && roleId.trim().isNotEmpty) {
      await SharedPrefsHelper.setString("roleId", roleId);
    } else {
      await SharedPrefsHelper.remove("roleId");
    }

    final staffId = data["staffId"]?.toString() ?? "";
    if (staffId.trim().isNotEmpty && staffId.toLowerCase() != "null") {
      await SharedPrefsHelper.setString("staffId", staffId);
    } else {
      await SharedPrefsHelper.remove("staffId");
    }

    await SharedPrefsHelper.setString("userId", userId);

    if (roleName.isNotEmpty) {
      final selectedRoleRoute = RoleModuleHelper.routeForRoleName(roleName);
      if (selectedRoleRoute != null) {
        successToast("Login Successful".tr);
        if (selectedRoleName != null) {
          Get.toNamed(selectedRoleRoute);
        } else {
          Get.offAllNamed(selectedRoleRoute);
        }
        return;
      }

      if (selectedRoleName != null) {
        await SharedPrefsHelper.clearAuthState();
        errorToast("This role is not supported in the app.".tr);
        return;
      }

      dio.Response? roleMasterResponse;
      try {
        roleMasterResponse = await authRepository.getRoleMaster();
      } catch (_) {
        await SharedPrefsHelper.clearAuthState();
        rethrow;
      }

      if (roleMasterResponse == null || roleMasterResponse.statusCode != 200) {
        await SharedPrefsHelper.clearAuthState();
        errorToast("Unable to load roles from role master.".tr);
        return;
      }

      final roleMasterRole = RoleModuleHelper.findMatchingRoleMasterEntry(
        roleMasterResponse.data,
        roleId: roleId ?? selectedRoleId ?? "",
        roleName: roleName,
      );
      if (roleMasterRole == null) {
        await SharedPrefsHelper.clearAuthState();
        errorToast("Logged-in role was not found in role master.".tr);
        return;
      }

      final roleMasterName =
          RoleModuleHelper.roleNameFromMasterEntry(roleMasterRole);
      final roleMasterRoute = RoleModuleHelper.routeForRoleName(roleMasterName);
      if (roleMasterRoute != null) {
        successToast("Login Successful".tr);
        Get.offAllNamed(roleMasterRoute);
        return;
      }
    }

    late final List<String> permittedMenuCodes;
    try {
      permittedMenuCodes = await _loadPermittedMenuCodes();
    } catch (_) {
      await SharedPrefsHelper.clearAuthState();
      rethrow;
    }
    await SharedPrefsHelper.setList(
      "permittedMenuCodes",
      permittedMenuCodes,
    );

    successToast("Login Successful".tr);
    _navigateForRole(permittedMenuCodes);
  }

  Future<void> _clearSessionState() async {
    await SharedPrefsHelper.clearAuthState();
  }

  Future<List<String>> _loadPermittedMenuCodes() async {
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
            (item) => item["isModuleEnabled"] == true && item["read"] == true)
        .map((item) => item["menuCode"]?.toString() ?? "")
        .where((code) => code.trim().isNotEmpty)
        .toSet()
        .toList();
  }

  void _navigateForRole(List<String> menuCodes) {
    final routes = <String>{};
    if (menuCodes.contains("MN09008") || menuCodes.contains("MN06008")) {
      routes.add(Routes.kitchenDashboard);
    }
    if (menuCodes.contains("MN06009")) {
      routes.add(Routes.masjidDashboard);
    }
    if (menuCodes.contains("MN08005") || menuCodes.contains("MN08006")) {
      routes.add(Routes.securityDashboard);
    }
    if (menuCodes.contains("MN08004") || menuCodes.contains("MN06007")) {
      routes.add(Routes.WARDEN_ATTENDANCE);
    }
    if (menuCodes.contains("MN06006") || menuCodes.contains("MN07012")) {
      routes.add(Routes.dashboard);
    }
    if (menuCodes.contains("MN10005")) {
      routes.add(Routes.sponsorDashboard);
    }

    if (routes.length == 1) {
      Get.offAllNamed(routes.single);
    } else if (routes.length > 1) {
      Get.offAllNamed(
        Routes.multiRoleUserDashboard,
        arguments: {
          "permittedMenuCodes": menuCodes,
        },
      );
    } else {
      errorToast("No permitted dashboard modules were found.".tr);
    }
  }
}
