import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/controllers/auth/login_controller.dart';
import 'package:my_new_app/app/custome_widgets/app_language_switcher.dart';
import 'package:my_new_app/app/helpers/flutter_toast.dart';
import 'package:my_new_app/app/helpers/role_module_helper.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:my_new_app/app/routes/app_routes.dart';
import 'package:my_new_app/app/theme/app_theme.dart';

class MultiRoleUserDashboardView extends StatefulWidget {
  const MultiRoleUserDashboardView({super.key});

  @override
  State<MultiRoleUserDashboardView> createState() =>
      _MultiRoleUserDashboardViewState();
}

class _MultiRoleUserDashboardViewState
    extends State<MultiRoleUserDashboardView> {
  String? selectedRole;
  List<String> _roleNames = [];
  List<String> _permittedMenuCodes = [];
  List<Map<String, dynamic>> _availableRoles = [];

  @override
  void initState() {
    super.initState();
    _availableRoles = _readAvailableRoles(Get.arguments);
    _roleNames = _readRoleNames(Get.arguments);
    _permittedMenuCodes = _readPermittedMenuCodes(Get.arguments);
    if (_availableRoles.isEmpty && _roleNames.isEmpty) {
      _loadSavedModules();
    }
  }

  List<Map<String, dynamic>> _readAvailableRoles(dynamic arguments) {
    final dynamic roles = arguments is Map ? arguments["availableRoles"] : null;
    if (roles is! List) return [];
    return roles
        .whereType<Map>()
        .map((role) => Map<String, dynamic>.from(role))
        .where((role) =>
            role["id"] != null &&
            role["id"].toString().trim().isNotEmpty &&
            role["name"] != null &&
            role["name"].toString().trim().isNotEmpty)
        .toList();
  }

  List<String> _readRoleNames(dynamic arguments) {
    final dynamic roleNames = arguments is Map ? arguments["roleNames"] : null;
    if (roleNames is! List) return [];
    return roleNames
        .map((value) => value?.toString().trim() ?? "")
        .where((value) => value.isNotEmpty)
        .toList();
  }

  List<String> _readPermittedMenuCodes(dynamic arguments) {
    final dynamic codes =
        arguments is Map ? arguments["permittedMenuCodes"] : null;
    if (codes is! List) return [];
    return codes
        .map((value) => value?.toString().trim() ?? "")
        .where((value) => value.isNotEmpty)
        .toList();
  }

  Future<void> _loadSavedModules() async {
    final roleNames = await SharedPrefsHelper.getList("roleNames");
    final menuCodes = await SharedPrefsHelper.getList("permittedMenuCodes");
    if (!mounted || (roleNames.isEmpty && menuCodes.isEmpty)) return;
    setState(() {
      _roleNames = roleNames;
      _permittedMenuCodes = menuCodes;
    });
  }

  List<_RoleModule> get availableModules {
    final modules = <_RoleModule>[];
    for (final code in _permittedMenuCodes) {
      final module = _RoleModule.fromMenuCode(code);
      if (module != null &&
          !modules.any((existing) => existing.route == module.route)) {
        modules.add(module);
      }
    }
    if (modules.isEmpty) {
      for (final roleName in _roleNames) {
        final route = RoleModuleHelper.routeForRoleName(roleName);
        if (route != null) {
          modules.add(_RoleModule(roleName: roleName, route: route));
        }
      }
    }
    return modules;
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.bgLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Text(
          "Logout".tr,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          "Are you sure you want to logout?".tr,
          style: const TextStyle(color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              "No".tr,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text("Yes".tr),
          ),
        ],
      ),
    );
    if (shouldLogout != true) return;

    if (Get.isRegistered<LoginController>()) {
      Get.find<LoginController>().clearCredentials();
      await Get.delete<LoginController>(force: true);
    }
    await SharedPrefsHelper.clearAuthState();
    Get.offAllNamed(Routes.login);
  }

  Future<void> accessSelectedModule() async {
    if (_availableRoles.isNotEmpty) {
      Map<String, dynamic>? selected;
      for (final role in _availableRoles) {
        if (role["id"].toString() == selectedRole) {
          selected = role;
          break;
        }
      }
      if (selected == null) {
        errorToast("Please select a role.".tr);
        return;
      }
      if (!Get.isRegistered<LoginController>()) {
        errorToast("Please sign in again to select a role.".tr);
        return;
      }
      await Get.find<LoginController>().selectRole(
        selected["id"].toString(),
        selected["name"].toString(),
      );
      return;
    }

    final modules = availableModules;
    _RoleModule? selectedModule;
    for (final module in modules) {
      if (module.roleName == selectedRole) {
        selectedModule = module;
        break;
      }
    }
    if (selectedModule == null) {
      errorToast("Please select a module.".tr);
      return;
    }

    await SharedPrefsHelper.setString("roleName", selectedModule.roleName);
    Get.toNamed(selectedModule.route);
  }

  @override
  Widget build(BuildContext context) {
    final modules = availableModules;
    final apiRoles = _availableRoles;
    final arguments = Get.arguments;
    final fullName =
        arguments is Map ? arguments["fullName"]?.toString() ?? "" : "";

    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.blue,
        title: Text(
          (apiRoles.isNotEmpty
              ? "Choose your role".tr
              : "Multi Role User Dashboard".tr),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          const AppLanguageSwitcher(),
          IconButton(
            tooltip: "Logout".tr,
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.dashboard_customize_outlined,
                    color: Colors.blue,
                    size: 72,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    fullName.isEmpty
                        ? "Choose a module to continue".tr
                        : "${"Welcome".tr}, $fullName",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    (apiRoles.isNotEmpty
                        ? "Select the role you want to use.".tr
                        : "Select the module you want to access.".tr),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 32),
                  DropdownButtonFormField<String>(
                    initialValue: apiRoles.any(
                      (role) => role["id"].toString() == selectedRole,
                    )
                        ? selectedRole
                        : modules.any(
                            (module) => module.roleName == selectedRole,
                          )
                            ? selectedRole
                            : null,
                    decoration: InputDecoration(
                      labelText: (apiRoles.isNotEmpty ? "Role" : "Module").tr,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    hint: Text("Select a module".tr),
                    items: apiRoles.isNotEmpty
                        ? apiRoles
                            .map(
                              (role) => DropdownMenuItem<String>(
                                value: role["id"].toString(),
                                child: Text(role["name"].toString().tr),
                              ),
                            )
                            .toList()
                        : modules
                            .map(
                              (module) => DropdownMenuItem<String>(
                                value: module.roleName,
                                child: Text(module.roleName.tr),
                              ),
                            )
                            .toList(),
                    onChanged: apiRoles.isEmpty && modules.isEmpty
                        ? null
                        : (value) => setState(() {
                              selectedRole = value;
                            }),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: apiRoles.isEmpty && modules.isEmpty
                          ? null
                          : accessSelectedModule,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        (apiRoles.isNotEmpty
                            ? "Continue".tr
                            : "Access Module".tr),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  if (apiRoles.isEmpty && modules.isEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      "No supported modules were found for this account.".tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleModule {
  const _RoleModule({
    required this.roleName,
    required this.route,
  });

  final String roleName;
  final String route;

  static _RoleModule? fromMenuCode(String menuCode) {
    if (menuCode == "MN09008" || menuCode == "MN06008") {
      return const _RoleModule(
        roleName: "Kitchen",
        route: Routes.kitchenDashboard,
      );
    }
    if (menuCode == "MN06009") {
      return const _RoleModule(
        roleName: "Masjid",
        route: Routes.masjidDashboard,
      );
    }
    if (menuCode == "MN08005" || menuCode == "MN08006") {
      return const _RoleModule(
        roleName: "Security",
        route: Routes.securityDashboard,
      );
    }
    if (menuCode == "MN08004" || menuCode == "MN06007") {
      return const _RoleModule(
        roleName: "Warden",
        route: Routes.WARDEN_ATTENDANCE,
      );
    }
    if (menuCode == "MN06006" || menuCode == "MN07012") {
      return const _RoleModule(
        roleName: "Teacher",
        route: Routes.dashboard,
      );
    }
    if (menuCode == "MN10005") {
      return const _RoleModule(
        roleName: "Sponsor",
        route: Routes.sponsorDashboard,
      );
    }
    return null;
  }
}
