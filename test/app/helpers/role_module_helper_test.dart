import 'package:flutter_test/flutter_test.dart';
import 'package:my_new_app/app/helpers/role_module_helper.dart';
import 'package:my_new_app/app/routes/app_routes.dart';

void main() {
  test('routes Teacher by role name without role-code metadata', () {
    expect(
      RoleModuleHelper.routeForRoleName('Teacher'),
      Routes.dashboard,
    );
  });

  test('routes plain Masjid role name to the Masjid dashboard', () {
    expect(
      RoleModuleHelper.routeForRoleName('Masjid'),
      Routes.masjidDashboard,
    );
  });

  test('routes Kitchen Supervisor to the Kitchen dashboard', () {
    expect(
      RoleModuleHelper.routeForRoleName('Kitchen Supervisor'),
      Routes.kitchenDashboard,
    );
  });

  test('routes Hostel Warden to the Warden module chooser', () {
    expect(
      RoleModuleHelper.routeForRoleName('Hostel Warden'),
      Routes.wardenModules,
    );
  });

  test('matches the selected role by ID in a wrapped role-master response', () {
    final match = RoleModuleHelper.findMatchingRoleMasterEntry(
      {
        'data': {
          'roles': [
            {'id': 12, 'roleName': 'Teacher'},
            {'id': 27, 'roleName': 'Masjid Incharge'},
          ],
        },
      },
      roleId: '27',
      roleName: 'Masjid Incharge',
    );

    expect(match?['roleName'], 'Masjid Incharge');
  });

  test('falls back to a normalized role name when IDs are unavailable', () {
    final match = RoleModuleHelper.findMatchingRoleMasterEntry(
      [
        {'name': 'Masjid-Incharge'},
      ],
      roleId: '',
      roleName: 'Masjid Incharge',
    );

    expect(match?['name'], 'Masjid-Incharge');
  });
}
