import 'package:dio/dio.dart' as dio;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/controllers/auth/login_controller.dart';
import 'package:my_new_app/app/helpers/shared_preferences.dart';
import 'package:my_new_app/app/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({this.roleName = "Teacher"});

  final String roleName;
  int permissionLoads = 0;

  @override
  Future<dio.Response> postlogin(requestBody) async {
    return dio.Response(
      requestOptions: dio.RequestOptions(path: "/auth/login"),
      statusCode: 200,
      data: {
        "accessToken": "test-access-token",
        "roleName": roleName,
        "roleId": "teacher-role",
      },
    );
  }

  @override
  Future<List<String>> getPermittedMenuCodes() async {
    permissionLoads++;
    return ["MN06006"];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel("PonnamKarthik/fluttertoast"),
      (call) async => null,
    );
    await SharedPrefsHelper.init();
  });

  tearDown(Get.reset);

  test(
    "navigates a supported selected role without loading module matrix permissions",
    () async {
      final repository = _FakeAuthRepository();
      final controller = LoginController(authRepository: repository)
        ..updateUsername("teacher")
        ..updatePassword("test-password");

      await controller.selectRole("teacher-role", "Teacher");

      expect(repository.permissionLoads, 0);
      expect(await SharedPrefsHelper.getString("roleName"), "Teacher");
      expect(await SharedPrefsHelper.getString("roleId"), "teacher-role");
    },
  );

  test("accepts Kitchen Supervisor as a supported selected role", () async {
    final repository = _FakeAuthRepository(roleName: "Kitchen Supervisor");
    final controller = LoginController(authRepository: repository)
      ..updateUsername("kitchen")
      ..updatePassword("test-password");

    await controller.selectRole("kitchen-role", "Kitchen Supervisor");

    expect(repository.permissionLoads, 0);
    expect(
      await SharedPrefsHelper.getString("roleName"),
      "Kitchen Supervisor",
    );
    expect(
      await SharedPrefsHelper.getString(SharedPrefsHelper.accessToken),
      "test-access-token",
    );
  });
}
