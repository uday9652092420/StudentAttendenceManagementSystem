import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_new_app/app/controllers/warden/warden_attendance_dashboard_controller.dart';
import 'package:my_new_app/app/repositories/wardenattendance/warden_repository.dart';

void main() {
  test('loads blocks from a standard data response envelope', () async {
    final controller = WardenAttendanceDashboardController(
      repository: _FakeWardenRepository(
        response: _response({
          'data': [
            {
              'id': 'block-1',
              'block_name': 'Block A',
              'floors': [],
            },
          ],
        }),
      ),
    );

    await controller.loadDashboard();

    expect(controller.blocks, hasLength(1));
    expect(controller.blocks.first.blockName, 'Block A');
    expect(controller.loadErrorMessage.value, isEmpty);
  });

  test('keeps a successful empty response distinct from a load error',
      () async {
    final controller = WardenAttendanceDashboardController(
      repository: _FakeWardenRepository(response: _response([])),
    );

    await controller.loadDashboard();

    expect(controller.blocks, isEmpty);
    expect(controller.loadErrorMessage.value, isEmpty);
  });

  test('reports an unexpected response instead of showing an empty result',
      () async {
    final controller = WardenAttendanceDashboardController(
      repository: _FakeWardenRepository(
        response: _response({'message': 'unexpected response'}),
      ),
    );

    await controller.loadDashboard();

    expect(controller.blocks, isEmpty);
    expect(controller.loadErrorMessage.value, isNotEmpty);
  });

  test('explains that Warden Attendance must be enabled after a 403', () async {
    final controller = WardenAttendanceDashboardController(
      repository: _FakeWardenRepository(
        error: DioException(
          requestOptions: RequestOptions(path: ''),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: ''),
            statusCode: 403,
            data: {
              'message':
                  'This Administration screen is disabled for this user.',
            },
          ),
        ),
      ),
    );

    await controller.loadDashboard();

    expect(
      controller.loadErrorMessage.value,
      'Warden Attendance is disabled. Ask your administrator to enable it.',
    );
  });
}

Response<dynamic> _response(dynamic data) {
  return Response<dynamic>(
    requestOptions: RequestOptions(path: ''),
    data: data,
    statusCode: 200,
  );
}

class _FakeWardenRepository extends WardenRepository {
  _FakeWardenRepository({this.response, this.error});

  final Response<dynamic>? response;
  final Object? error;

  @override
  Future<Response?> getBlocksStructure({bool rethrowErrors = false}) async {
    if (error != null) throw error!;
    return response;
  }
}
