import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/routes/app_routes.dart';
import 'package:my_new_app/app/views/warden/warden_gate_pass_create_view.dart';
import 'package:my_new_app/app/views/warden/warden_gate_pass_dashboard_view.dart';
import 'package:my_new_app/app/views/warden/warden_modules_view.dart';

void main() {
  testWidgets('Hostel Attendance opens the existing Warden dashboard', (
    tester,
  ) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(
            name: Routes.WARDEN_ATTENDANCE,
            page: () => const Scaffold(body: Text('Floor-wise attendance')),
          ),
        ],
        home: const WardenModulesView(),
      ),
    );

    expect(find.text('Gate Pass Issue'), findsOneWidget);
    await tester.tap(find.text('Hostel Attendance'));
    await tester.pumpAndSettle();

    expect(find.text('Floor-wise attendance'), findsOneWidget);
  });

  testWidgets('Gate Pass Issue opens its dashboard and creation screen', (
    tester,
  ) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage(
            name: Routes.wardenGatePassDashboard,
            page: () => const WardenGatePassDashboardView(),
          ),
          GetPage(
            name: Routes.wardenGatePassCreate,
            page: () => const WardenGatePassCreateView(),
          ),
        ],
        home: const WardenModulesView(),
      ),
    );

    await tester.tap(find.text('Gate Pass Issue'));
    await tester.pumpAndSettle();
    expect(find.text('No records yet.'), findsOneWidget);
    expect(find.text('Create Gate Pass'), findsOneWidget);

    for (final label in ['Create Gate Pass', 'Apply Filters']) {
      final buttonFinder = find.widgetWithText(FilledButton, label);
      final button = tester.widget<FilledButton>(buttonFinder);
      expect(button.style!.backgroundColor!.resolve({}), Colors.blue);
      expect(
        (button.style!.shape!.resolve({}) as RoundedRectangleBorder)
            .borderRadius,
        BorderRadius.circular(8),
      );
    }

    await tester.tap(find.text('Create Gate Pass').first);
    await tester.pumpAndSettle();
    expect(find.text('Student Name'), findsOneWidget);
    expect(find.text('Reason'), findsOneWidget);
    expect(find.text('Time Duration'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Print'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);

    final formButtons = tester.widgetList<FilledButton>(
      find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    expect(formButtons, isNotEmpty);
    for (final button in formButtons) {
      expect(button.style!.backgroundColor!.resolve({}), Colors.blue);
      expect(button.style!.foregroundColor!.resolve({}), Colors.white);
      expect(
        (button.style!.shape!.resolve({}) as RoundedRectangleBorder)
            .borderRadius,
        BorderRadius.circular(8),
      );
    }
  });
}

void _setMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
