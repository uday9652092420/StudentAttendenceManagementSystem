import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:my_new_app/app/helpers/console_print.dart';
import 'package:my_new_app/app/models/warden/HostelBlockModel.dart';
import 'package:my_new_app/app/models/warden/dashboardmodel.dart';
import 'package:my_new_app/app/repositories/wardenattendance/warden_repository.dart';

class WardenAttendanceDashboardController extends GetxController {
  WardenAttendanceDashboardController({WardenRepository? repository})
      : repository = repository ?? WardenRepository();

  RxBool isLoading = false.obs;

  final WardenRepository repository;

  RxString loadErrorMessage = ''.obs;

  RxList<FloorAttendanceSummary> floorSummary = <FloorAttendanceSummary>[].obs;

  RxList<HostelBlockModel> blocks = <HostelBlockModel>[].obs;

  Rx<HostelBlockModel?> selectedBlock = Rx<HostelBlockModel?>(null);

  RxString selectedBlockId = "".obs;

  int get totalPresent => floorSummary.fold(0, (sum, e) => sum + e.present);

  int get totalAbsent => floorSummary.fold(0, (sum, e) => sum + e.absent);

  int get totalLeave => floorSummary.fold(0, (sum, e) => sum + e.leave);

  int get totalOutPass => floorSummary.fold(0, (sum, e) => sum + e.outPass);

  int get totalStudents =>
      floorSummary.fold(0, (sum, e) => sum + e.totalStudents);
  Rx<DateTime> selectedDate = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    var blocksLoaded = false;
    try {
      isLoading.value = true;
      loadErrorMessage.value = '';
      blocks.clear();
      floorSummary.clear();
      selectedBlock.value = null;
      selectedBlockId.value = '';

      final response = await repository.getBlocksStructure(rethrowErrors: true);

      if (response == null) {
        loadErrorMessage.value = 'Unable to load blocks. Please try again.';
        return;
      }

      if (response.statusCode != 200) {
        loadErrorMessage.value = 'Unable to load blocks. Please try again.';
        consolePrint('LOAD BLOCK ERROR: HTTP ${response.statusCode}');
        return;
      }

      final jsonList = _extractBlocks(response.data);
      blocks.assignAll(
        jsonList.map(
          (block) => HostelBlockModel.fromJson(
            Map<String, dynamic>.from(block as Map),
          ),
        ),
      );
      blocksLoaded = true;

      if (blocks.isNotEmpty) {
        selectedBlock.value = blocks.first;
        selectedBlockId.value = blocks.first.id;
        await loadFloorAttendanceSummary();
      }
    } on DioException catch (error) {
      if (!blocksLoaded) {
        loadErrorMessage.value = _blockLoadErrorMessage(error);
      }
      consolePrint(
        'LOAD BLOCK ERROR: ${error.type}'
        '${error.response?.statusCode == null ? '' : ' (HTTP ${error.response!.statusCode})'}',
      );
    } on FormatException catch (error) {
      if (!blocksLoaded) {
        loadErrorMessage.value = 'Unable to load blocks. Please try again.';
      }
      consolePrint('LOAD BLOCK ERROR: ${error.message}');
    } catch (error) {
      if (!blocksLoaded) {
        loadErrorMessage.value = 'Unable to load blocks. Please try again.';
      }
      consolePrint('LOAD BLOCK ERROR: ${error.runtimeType}');
    } finally {
      isLoading.value = false;
    }
  }

  String _blockLoadErrorMessage(DioException error) {
    if (error.response?.statusCode == 403) {
      final responseData = error.response?.data;
      final serverMessage = responseData is Map
          ? responseData['message'] ?? responseData['error']
          : null;

      if (serverMessage is String &&
          serverMessage.toLowerCase().contains(
                'this administration screen is disabled',
              )) {
        return 'Warden Attendance is disabled. Ask your administrator to enable it.';
      }

      return 'Access to Warden blocks was denied. Ask your administrator to enable Warden Attendance.';
    }

    return 'Unable to load blocks. Please try again.';
  }

  List<dynamic> _extractBlocks(dynamic responseData) {
    if (responseData is List) return responseData;

    if (responseData is Map) {
      final data = responseData['data'];
      final blocks = responseData['blocks'];
      final candidate = data ?? blocks;

      if (candidate is List) return candidate;
      if (candidate is Map && candidate['blocks'] is List) {
        return candidate['blocks'] as List<dynamic>;
      }
    }

    throw const FormatException('Unexpected blocks response format.');
  }

  Future<void> loadFloorAttendanceSummary() async {
    floorSummary.clear();

    if (selectedBlock.value == null) return;

    final date = DateFormat("yyyy-MM-dd").format(selectedDate.value);

    for (final floor in selectedBlock.value!.floors) {
      final response = await repository.getFloorAttendanceSummary(
        buildingId: selectedBlock.value!.id,
        floorId: floor.id,
        date: date,
      );

      if (response != null && response.statusCode == 200) {
        if (response.data == null) {
          floorSummary.add(
            FloorAttendanceSummary(
              floorId: floor.id,
              floorName: floor.floorLabel,
              totalStudents: 0,
              present: 0,
              absent: 0,
              leave: 0,
              outPass: 0,
              sessionStatus: "Not Taken",
            ),
          );

          continue;
        }

        final Map<String, dynamic> data = response.data as Map<String, dynamic>;

        final List entries = data["entries"] ?? [];

        final present =
            entries.where((e) => e["attendance_status"] == "present").length;

        final absent =
            entries.where((e) => e["attendance_status"] == "absent").length;

        final leave =
            entries.where((e) => e["attendance_status"] == "leave").length;

        final outPass =
            entries.where((e) =>
                e["attendance_status"] == "out_pass" ||
                e["attendance_status"] == "outpass").length;

        floorSummary.add(
          FloorAttendanceSummary(
            floorId: floor.id,
            floorName: floor.floorLabel,
            totalStudents: entries.length,
            present: present,
            absent: absent,
            leave: leave,
            outPass: outPass,
            sessionStatus: data["session_status"] ?? "-",
          ),
        );
      }
    }
  }

  Future<void> changeBlock(String id) async {
    selectedBlockId.value = id;

    selectedBlock.value = blocks.firstWhere(
      (e) => e.id == id,
    );

    await loadFloorAttendanceSummary();
  }

  String get formattedDate =>
      DateFormat("dd/MM/yyyy").format(selectedDate.value);
}
