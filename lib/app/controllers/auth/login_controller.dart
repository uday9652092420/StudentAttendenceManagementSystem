import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/helpers/flutter_toast.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:my_new_app/app/models/dashboard/login_model.dart';
import 'package:my_new_app/app/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class LoginController extends GetxController {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final AuthRepository authRepository = AuthRepository();
  final RxBool isLoading = false.obs;

  Future<void> login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();
    if (username.isEmpty || password.isEmpty) {
      errorToast("Please enter username and password".tr);
      return;
    }

    await _submitLogin(
      LoginModel(username: username, password: password),
    );
  }

  Future<void> selectRole(String roleId, String roleName) async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();
    if (username.isEmpty || password.isEmpty || roleId.trim().isEmpty) {
      errorToast("Unable to continue. Please sign in again.".tr);
      return;
    }

    await _submitLogin(
      LoginModel(
        username: username,
        password: password,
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
    } on DioException catch (error) {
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
    final username =
        data["username"]?.toString() ?? usernameController.text.trim();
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
    await SharedPrefsHelper.setString("username", username);
    await SharedPrefsHelper.setString("fullName", fullName);
    await SharedPrefsHelper.setString("roleName", roleName);
    await SharedPrefsHelper.setList("roleNames", roleNames);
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

    if (roleName.toLowerCase().contains("masjid") ||
        roleName.toLowerCase().contains("sponsor")) {
      await SharedPrefsHelper.setString("userId", userId);
    }

    successToast("Login Successful".tr);
    _navigateForRole(roleName, roleNames);
  }

  void _navigateForRole(String roleName, List<String> roleNames) {
    final role = roleName.toLowerCase();
    if (role.contains("security")) {
      Get.offAllNamed(Routes.securityDashboard);
    } else if (role.contains("warden")) {
      Get.offAllNamed(Routes.WARDEN_ATTENDANCE);
    } else if (role.contains("teacher") || role.contains("lecturer")) {
      Get.offAllNamed(Routes.dashboard);
    } else if (role.contains("kitchen")) {
      Get.offAllNamed(Routes.kitchenDashboard);
    } else if (role.contains("masjid")) {
      Get.offAllNamed(Routes.masjidDashboard);
    } else if (role.contains("sponsor")) {
      Get.offAllNamed(Routes.sponsorDashboard);
    } else if (roleNames.isNotEmpty) {
      Get.offAllNamed(
        Routes.multiRoleUserDashboard,
        arguments: {"roleNames": roleNames},
      );
    } else {
      errorToast("Role not supported.".tr);
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
