import 'package:flutter_test/flutter_test.dart';
import 'package:my_new_app/app/helpers/role_module_helper.dart';

void main() {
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
