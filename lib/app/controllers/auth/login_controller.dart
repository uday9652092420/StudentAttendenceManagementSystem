import 'dart:async';

import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:my_new_app/app/helpers/flutter_toast.dart';
import 'package:my_new_app/app/helpers/role_module_helper.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:my_new_app/app/models/dashboard/login_model.dart';
import 'package:my_new_app/app/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class LoginController extends GetxController {
  LoginController({AuthRepository? authRepository})
      : authRepository = authRepository ?? AuthRepository();

  String username = "";
  String password = "";

  final AuthRepository authRepository;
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
            "fullName": _readFullName(body),
            "username": _readUsername(body, fallback: username.trim()),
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

  String _readFullName(Map<dynamic, dynamic> data) {
    final fullName = _readUserField(
      data,
      const [
        "fullName",
        "full_name",
        "userFullName",
        "user_full_name",
        "displayName",
        "display_name",
        "name",
        "Name",
      ],
    );
    if (fullName.isNotEmpty) return fullName;

    final firstName = _readUserField(
      data,
      const ["firstName", "first_name"],
    );
    final lastName = _readUserField(
      data,
      const ["lastName", "last_name"],
    );
    return [firstName, lastName].where((part) => part.isNotEmpty).join(" ");
  }

  String _readUsername(
    Map<dynamic, dynamic> data, {
    String fallback = "",
  }) {
    final value = _readUserField(
      data,
      const ["username", "userName", "user_name", "Username"],
    );
    return value.isEmpty ? fallback : value;
  }

  String _readUserField(Map<dynamic, dynamic> data, List<String> keys) {
    final sources = _userResponseMaps(data);

    for (final source in sources) {
      for (final key in keys) {
        final normalizedKey = _normalizeResponseKey(key);
        for (final entry in source.entries) {
          if (_normalizeResponseKey(entry.key.toString()) != normalizedKey) {
            continue;
          }
          final value = entry.value;
          if (value == null || value is Map || value is Iterable) continue;
          final text = value.toString().trim();
          if (text.isNotEmpty && text.toLowerCase() != "null") return text;
        }
      }
    }
    return "";
  }

  List<Map> _userResponseMaps(Map<dynamic, dynamic> data, [int depth = 0]) {
    final sources = <Map>[data];
    if (depth >= 3) return sources;

    const userContainerKeys = {
      "data",
      "user",
      "profile",
      "account",
      "userdetails",
      "userinfo",
      "userdata",
      "userprofile",
      "personalinfo",
      "employee",
      "staff",
      "result",
    };
    for (final entry in data.entries) {
      if (userContainerKeys
              .contains(_normalizeResponseKey(entry.key.toString())) &&
          entry.value is Map) {
        sources.addAll(
          _userResponseMaps(
            Map<dynamic, dynamic>.from(entry.value as Map),
            depth + 1,
          ),
        );
      }
    }
    return sources;
  }

  String _normalizeResponseKey(String value) =>
      value.toLowerCase().replaceAll(RegExp(r"[^a-z0-9]"), "");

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
    final usernameValue = _readUsername(data, fallback: username.trim());
    final fullName = _readFullName(data);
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
      final selectedRoleRoute = _routeForRoleName(roleName);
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
      final roleMasterRoute = _routeForRoleName(roleMasterName);
      if (roleMasterRoute != null) {
        successToast("Login Successful".tr);
        Get.offAllNamed(roleMasterRoute);
        return;
      }
    }

    final permittedMenuCodes = await _loadAndSavePermittedMenuCodes();
    successToast("Login Successful".tr);
    _navigateForRole(permittedMenuCodes);
  }

  String? _routeForRoleName(String roleName) {
    return RoleModuleHelper.routeForRoleName(roleName);
  }

  Future<List<String>> _loadAndSavePermittedMenuCodes() async {
    try {
      final permittedMenuCodes = await authRepository.getPermittedMenuCodes();
      await SharedPrefsHelper.setList(
        "permittedMenuCodes",
        permittedMenuCodes,
      );
      return permittedMenuCodes;
    } catch (_) {
      await SharedPrefsHelper.clearAuthState();
      rethrow;
    }
  }

  Future<void> _clearSessionState() async {
    await SharedPrefsHelper.clearAuthState();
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
      routes.add(Routes.wardenModules);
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
