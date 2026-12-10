import 'package:flutter_test/flutter_test.dart';
import 'package:my_new_app/app/models/dashboard/login_model.dart';

void main() {
  test('login requests choose a role and include roleId only when selected',
      () {
    final initialRequest = LoginModel(
      username: 'teacher',
      password: 'password',
    ).toJson();
    final roleRequest = LoginModel(
      username: 'teacher',
      password: 'password',
      roleId: 'masjid-role-id',
    ).toJson();

    expect(initialRequest, {
      'username': 'teacher',
      'password': 'password',
      'chooseRole': true,
    });
    expect(roleRequest, {
      'username': 'teacher',
      'password': 'password',
      'chooseRole': true,
      'roleId': 'masjid-role-id',
    });
  });
}
