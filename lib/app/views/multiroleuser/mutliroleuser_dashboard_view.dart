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
  int _selectedTabIndex = 0;
  String _fullName = "";
  String _username = "";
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
    final arguments = Get.arguments;
    if (arguments is Map) {
      _fullName = arguments["fullName"]?.toString().trim() ?? "";
      _username = arguments["username"]?.toString().trim() ?? "";
    }
    _loadProfileDetails();
    if (_availableRoles.isEmpty && _roleNames.isEmpty) {
      _loadSavedModules();
    }
  }

  Future<void> _loadProfileDetails() async {
    final savedFullName = await SharedPrefsHelper.getString("fullName");
    final savedUsername = await SharedPrefsHelper.getString("username");
    if (!mounted) return;
    setState(() {
      if (_fullName.isEmpty) _fullName = savedFullName;
      if (_username.isEmpty) _username = savedUsername;
    });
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
    final roleOptions = apiRoles.isNotEmpty
        ? apiRoles
            .map(
              (role) => _RoleOption(
                value: role["id"].toString(),
                name: role["name"].toString(),
              ),
            )
            .toList()
        : modules
            .map(
              (module) => _RoleOption(
                value: module.roleName,
                name: module.roleName,
              ),
            )
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.blue,
        leading: _selectedTabIndex == 1
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => setState(() => _selectedTabIndex = 0),
              )
            : null,
        title: Text(
          _selectedTabIndex == 1
              ? "btm_menu_profile".tr
              : apiRoles.isNotEmpty
                  ? "Choose your role".tr
                  : "Multi Role User Dashboard".tr,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: const [AppLanguageSwitcher()],
      ),
      body: SafeArea(
        child: _selectedTabIndex == 1
            ? _buildProfileContent()
            : Center(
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
                          _fullName.isEmpty
                              ? "Choose a module to continue".tr
                              : "${"Welcome".tr}, $_fullName",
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
                        const SizedBox(height: 24),
                        if (roleOptions.isNotEmpty)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: roleOptions.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1.15,
                            ),
                            itemBuilder: (context, index) {
                              final role = roleOptions[index];
                              final isSelected = selectedRole == role.value;
                              return Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () async {
                                    setState(() {
                                      selectedRole = role.value;
                                    });
                                    await accessSelectedModule();
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.blue
                                            : Colors.grey.shade300,
                                        width: isSelected ? 2 : 1,
                                      ),
                                      color: isSelected
                                          ? Colors.blue.withValues(alpha: 0.06)
                                          : Colors.white,
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          _iconForRole(role.name),
                                          color: Colors.blue,
                                          size: 34,
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          role.name.tr,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                                ? Colors.blue.shade800
                                                : Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 20),
                        if (roleOptions.isEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            "No supported modules were found for this account."
                                .tr,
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
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Colors.grey.shade200),
            ),
          ),
          child: Row(
            children: [
              _bottomNavigationItem(
                icon: Icons.home_outlined,
                label: "btm_menu_home".tr,
                isSelected: _selectedTabIndex == 0,
                onTap: () => setState(() => _selectedTabIndex = 0),
              ),
              _bottomNavigationItem(
                icon: Icons.person_outline,
                label: "btm_menu_profile".tr,
                isSelected: _selectedTabIndex == 1,
                onTap: () => setState(() => _selectedTabIndex = 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomNavigationItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = isSelected ? Colors.blue : Colors.black87;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileContent() {
    final displayName = _fullName.isEmpty ? "-" : _fullName;
    final displayUsername = _username.isEmpty ? "-" : _username;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: Colors.blue.shade50,
                child: Icon(
                  Icons.person_outline,
                  color: Colors.blue.shade700,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                displayName == "-" ? "btm_menu_profile".tr : displayName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _profileDetailRow("Name".tr, displayName),
                      const Divider(height: 28),
                      _profileDetailRow("Username".tr, displayUsername),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _confirmLogout,
                  icon: const Icon(Icons.logout_rounded),
                  label: Text("Logout".tr),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  IconData _iconForRole(String roleName) {
    switch (roleName.toLowerCase()) {
      case "masjid":
        return Icons.mosque_outlined;
      case "kitchen":
        return Icons.restaurant_outlined;
      case "security":
        return Icons.security_outlined;
      case "sponsor":
        return Icons.volunteer_activism_outlined;
      case "teacher":
        return Icons.school_outlined;
      case "warden":
        return Icons.shield_outlined;
      default:
        return Icons.dashboard_outlined;
    }
  }
}

class _RoleOption {
  const _RoleOption({
    required this.value,
    required this.name,
  });

  final String value;
  final String name;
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
        route: Routes.wardenModules,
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
