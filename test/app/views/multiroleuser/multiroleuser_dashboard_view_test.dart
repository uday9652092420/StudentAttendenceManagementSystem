import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/bindings/auth/login_binding.dart';
import 'package:my_new_app/app/controllers/auth/login_controller.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:my_new_app/app/localization/localization.dart';
import 'package:my_new_app/app/theme/app_theme.dart';
import 'package:my_new_app/app/routes/app_routes.dart';
import 'package:my_new_app/app/views/auth/login_page_view.dart';
import 'package:my_new_app/app/views/multiroleuser/mutliroleuser_dashboard_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLoginController extends LoginController {
  String? selectedRoleId;
  String? selectedRoleName;

  @override
  Future<void> selectRole(String roleId, String roleName) async {
    selectedRoleId = roleId;
    selectedRoleName = roleName;
  }
}

void main() {
  testWidgets('translates the welcome label into Urdu', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        translations: Localization(),
        locale: Localization.localeUrdu,
        home: Builder(
          builder: (_) => Text('Welcome'.tr),
        ),
      ),
    );

    expect(find.text('خوش آمدید'), findsOneWidget);
  });

  testWidgets('restores supported modules from assigned role names', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'fullName': 'Aisha Khan',
      'username': 'aisha',
      'roleNames': [
        'Lecturer',
        'Hostel Warden',
        'Kitchen Supervisor',
        'Masjid Incharge',
      ],
    });
    await SharedPrefsHelper.init();

    await tester.pumpWidget(
      GetMaterialApp(
        translations: Localization(),
        locale: Localization.localeEnglishUS,
        home: const MultiRoleUserDashboardView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.language), findsOneWidget);
    expect(find.byIcon(Icons.logout_rounded), findsNothing);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Aisha Khan'), findsWidgets);
    expect(find.text('aisha'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Logout'), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(find.byIcon(Icons.logout_rounded), findsNothing);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
    await tester.pumpAndSettle();

    final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
    expect(dialog.backgroundColor, AppColors.bgLight);
    expect(
      (dialog.shape as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(12),
    );
    final confirmButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Yes'),
    );
    expect(
      confirmButton.style!.backgroundColor!.resolve({}),
      AppColors.blue,
    );
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(
      find.text('No supported modules were found for this account.'),
      findsNothing,
    );

    expect(find.byType(GridView), findsOneWidget);
    expect(find.byIcon(Icons.logout_rounded), findsNothing);
    expect(find.text('Lecturer'), findsOneWidget);
    expect(find.text('Hostel Warden'), findsOneWidget);
    expect(find.text('Kitchen Supervisor'), findsOneWidget);
    expect(find.text('Masjid Incharge'), findsOneWidget);
  });

  testWidgets('tapping a module opens it without a Continue button', (
    tester,
  ) async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsHelper.init();
    final controller = _FakeLoginController();
    Get.put<LoginController>(controller);

    await tester.pumpWidget(
      GetMaterialApp(
        translations: Localization(),
        locale: Localization.localeEnglishUS,
        getPages: [
          GetPage(
            name: Routes.multiRoleUserDashboard,
            page: () => const MultiRoleUserDashboardView(),
          ),
        ],
        home: const Scaffold(),
      ),
    );
    Get.toNamed(
      Routes.multiRoleUserDashboard,
      arguments: {
        'availableRoles': [
          {'id': 'masjid-role', 'name': 'Masjid Incharge'},
        ],
      },
    );
    await tester.pumpAndSettle();

    expect(find.text('Continue'), findsNothing);
    expect(find.text('Access Module'), findsNothing);
    await tester.tap(find.text('Masjid Incharge'));
    await tester.pumpAndSettle();

    expect(controller.selectedRoleId, 'masjid-role');
    expect(controller.selectedRoleName, 'Masjid Incharge');
    await tester.pumpWidget(const SizedBox.shrink());
    Get.reset();
  });

  testWidgets('logout opens login with a fresh text controller', (
    tester,
  ) async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    await SharedPrefsHelper.init();

    await tester.pumpWidget(
      GetMaterialApp(
        translations: Localization(),
        locale: Localization.localeEnglishUS,
        getPages: [
          GetPage(
            name: Routes.multiRoleUserDashboard,
            page: () => const MultiRoleUserDashboardView(),
          ),
          GetPage(
            name: Routes.login,
            page: () => const LoginPageView(),
            binding: LoginBinding(),
          ),
        ],
        initialRoute: Routes.login,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'test-user');
    await tester.enterText(
      find.byKey(const Key('login-password-field')),
      'test-password',
    );
    Get.toNamed(
      Routes.multiRoleUserDashboard,
      arguments: {
        'fullName': 'Amina Khan',
        'username': 'amina',
        'availableRoles': [
          {'id': 'masjid-role', 'name': 'Masjid Incharge'},
          {'id': 'kitchen-role', 'name': 'Kitchen Supervisor'},
        ],
      },
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.arrow_back), findsNothing);
    expect(find.text('Masjid Incharge'), findsOneWidget);
    expect(find.text('Kitchen Supervisor'), findsOneWidget);
    expect(find.text('Security'), findsNothing);
    expect(find.text('Teacher'), findsNothing);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Amina Khan'), findsWidgets);
    expect(find.text('amina'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    final passwordField = find.byKey(const Key('login-password-field'));
    expect(passwordField, findsOneWidget);
    await tester.enterText(passwordField, 'new-password');
    expect(tester.widget<TextField>(passwordField).controller!.text,
        'new-password');
    await tester.pumpWidget(const SizedBox.shrink());
    Get.reset();
  });
}
