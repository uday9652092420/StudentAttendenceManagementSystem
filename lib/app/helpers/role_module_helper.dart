import '../routes/app_routes.dart';

class RoleModuleHelper {
  static Map<String, dynamic>? findMatchingRoleMasterEntry(
    dynamic response, {
    required String roleId,
    required String roleName,
  }) {
    final roles = _extractRoleEntries(response);
    final normalizedId = roleId.trim();
    if (normalizedId.isNotEmpty) {
      for (final role in roles) {
        final id = _firstValue(
          role,
          const ["id", "roleId", "role_id", "roleMasterId", "role_master_id"],
        );
        if (id == normalizedId) return role;
      }
    }

    final normalizedName = _normalize(roleName);
    if (normalizedName.isEmpty) return null;
    for (final role in roles) {
      final name = _firstValue(
        role,
        const ["roleName", "role_name", "name", "title"],
      );
      if (_normalize(name) == normalizedName) return role;
    }
    return null;
  }

  static String roleNameFromMasterEntry(Map<String, dynamic> role) =>
      _firstValue(
        role,
        const ["roleName", "role_name", "name", "title"],
      );

  static String _firstValue(Map<String, dynamic> value, List<String> keys) {
    for (final key in keys) {
      final item = value[key];
      if (item != null && item.toString().trim().isNotEmpty) {
        return item.toString().trim();
      }
    }
    return "";
  }

  static String _normalize(String value) =>
      value.toLowerCase().replaceAll(RegExp(r"[^a-z0-9]"), "");

  static List<Map<String, dynamic>> _extractRoleEntries(
    dynamic value, [
    int depth = 0,
  ]) {
    if (depth > 4) return [];
    if (value is List) {
      return value
          .whereType<Map>()
          .map((role) => Map<String, dynamic>.from(role))
          .toList();
    }
    if (value is! Map) return [];

    final map = Map<String, dynamic>.from(value);
    for (final key in const [
      "data",
      "roles",
      "items",
      "results",
      "roleMasters",
      "role_masters",
      "roleMaster",
      "role_master",
      "roleList",
      "role_list",
      "rows",
    ]) {
      final entries = _extractRoleEntries(map[key], depth + 1);
      if (entries.isNotEmpty) return entries;
    }

    if (const ["roleName", "role_name", "name", "title"].any(map.containsKey)) {
      return [map];
    }
    return [];
  }

  static String? routeForRoleName(String roleName) {
    final normalizedRole =
        roleName.toLowerCase().replaceAll(RegExp(r"[^a-z0-9]"), "");
    if (normalizedRole.contains("security") ||
        normalizedRole.contains("guard")) {
      return Routes.securityDashboard;
    }
    if (normalizedRole.contains("warden")) {
      return Routes.WARDEN_ATTENDANCE;
    }
    if (normalizedRole.contains("teacher") ||
        normalizedRole.contains("lecturer") ||
        normalizedRole.contains("student")) {
      return Routes.dashboard;
    }
    if (normalizedRole.contains("kitchen")) {
      return Routes.kitchenDashboard;
    }
    if (normalizedRole == "masjid" ||
        normalizedRole == "masjidincharge" ||
        normalizedRole == "masjidincharg") {
      return Routes.masjidDashboard;
    }
    if (normalizedRole.contains("sponsor")) {
      return Routes.sponsorDashboard;
    }
    return null;
  }
}
