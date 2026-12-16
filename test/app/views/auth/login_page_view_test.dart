import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/controllers/auth/login_controller.dart';
import 'package:my_new_app/app/views/auth/login_page_view.dart';

void main() {
  testWidgets('password visibility can be toggled', (tester) async {
    Get.reset();
    Get.put(LoginController());

    await tester.pumpWidget(
      const GetMaterialApp(home: LoginPageView()),
    );

    final passwordField = find.byKey(const Key('login-password-field'));
    await tester.enterText(passwordField, 'login-secret');
    expect(Get.find<LoginController>().password, 'login-secret');
    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);

    await tester.tap(find.byKey(const Key('toggle-password-visibility')));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(passwordField).obscureText, isFalse);
    Get.reset();
  });
}
