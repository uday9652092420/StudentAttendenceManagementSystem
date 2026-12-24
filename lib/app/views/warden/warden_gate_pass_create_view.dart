import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:my_new_app/app/controllers/warden/gate_pass_issue_controller.dart';
import 'package:my_new_app/app/custome_widgets/app_language_switcher.dart';
import 'package:qr_flutter/qr_flutter.dart';

class WardenGatePassCreateView extends StatefulWidget {
  const WardenGatePassCreateView({super.key});

  @override
  State<WardenGatePassCreateView> createState() =>
      _WardenGatePassCreateViewState();
}

class _WardenGatePassCreateViewState extends State<WardenGatePassCreateView> {
  final GatePassIssueController controller = Get.find();
  final TextEditingController _gatePassNoController = TextEditingController();
  final TextEditingController _studentController = TextEditingController();
  final TextEditingController _approvedByController = TextEditingController();
  final TextEditingController _otherReasonController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _gatePassId;
  bool _hasSaved = false;
  TimeOfDay? _outTime;
  TimeOfDay? _returnTime;

  @override
  void initState() {
    super.initState();
    final arguments = Get.arguments;
    _gatePassId = arguments is Map
        ? arguments["gatePassId"]?.toString()
        : arguments?.toString();
    _initializeForm();
  }

  @override
  void dispose() {
    _gatePassNoController.dispose();
    _studentController.dispose();
    _approvedByController.dispose();
    _otherReasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _initializeForm() async {
    await controller.initializeForm(id: _gatePassId);
    if (!mounted) return;
    _syncTextFields();
    setState(() {
      _outTime = _parseTime(controller.outTime.value);
      _returnTime = _parseTime(controller.returnTime.value);
    });
  }

  void _syncTextFields() {
    _gatePassNoController.text = controller.gatePassNo.value;
    _approvedByController.text = controller.approvedBy.value;
    _otherReasonController.text = controller.otherReason.value;
    _notesController.text = controller.notes.value;
    final student = controller.selectedStudent.value;
    _studentController.text =
        student == null ? "" : controller.studentName(student);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Get.back(result: _hasSaved),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Obx(
          () => Text(
            (controller.isEditing ? "Edit Gate Pass" : "Create Gate Pass").tr,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        actions: const [AppLanguageSwitcher()],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isFormLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.formError.isNotEmpty &&
              controller.gatePassNo.value.isEmpty) {
            return _buildLoadError(controller.formError.value);
          }

          final reasons = [
            "Home",
            "Medical",
            "Personal",
            "Family Visit",
            "Other",
          ];
          if (controller.reason.value.isNotEmpty &&
              !reasons.contains(controller.reason.value)) {
            reasons.insert(0, controller.reason.value);
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final contentWidth =
                  (constraints.maxWidth - 32).clamp(0.0, 1100.0).toDouble();
              final fieldWidth =
                  contentWidth > 760 ? (contentWidth - 32) / 3 : contentWidth;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          "Create, print and manage gate passes for hostel residents."
                              .tr,
                          style: TextStyle(color: Colors.blueGrey.shade600),
                        ),
                        if (controller.formError.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _errorBanner(controller.formError.value),
                        ],
                        if (controller.classLoadDiagnostic.value.isNotEmpty ||
                            controller.roomLoadDiagnostic.value.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xffFFF7ED),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xffFDBA74),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "API Diagnostics",
                                  style: TextStyle(
                                    color: Colors.brown.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (controller
                                    .classLoadDiagnostic.value.isNotEmpty)
                                  Text(controller.classLoadDiagnostic.value),
                                if (controller
                                    .roomLoadDiagnostic.value.isNotEmpty)
                                  Text(controller.roomLoadDiagnostic.value),
                              ],
                            ),
                          ),
                        ],
                        if (controller.approvalStatus.value
                                .trim()
                                .toLowerCase() ==
                            "pending_education") ...[
                          const SizedBox(height: 12),
                          _approvalBanner(),
                        ],
                        const SizedBox(height: 20),
                        Card(
                          color: Colors.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Wrap(
                              spacing: 16,
                              runSpacing: 18,
                              children: [
                                _field(
                                  fieldWidth,
                                  "Gate Pass No".tr,
                                  TextFormField(
                                    controller: _gatePassNoController,
                                    readOnly: true,
                                    decoration: _decoration(),
                                  ),
                                ),
                                _field(
                                  fieldWidth,
                                  "Course".tr,
                                  DropdownButtonFormField<String>(
                                    key: ValueKey(
                                      "gate-pass-course-${controller.selectedCourseId.value}",
                                    ),
                                    initialValue: controller
                                            .selectedCourseId.value.isEmpty
                                        ? null
                                        : controller.selectedCourseId.value,
                                    isExpanded: true,
                                    decoration: _decoration(),
                                    hint: Text("Select Course".tr),
                                    items: controller.courseOptions
                                        .map(
                                          (course) => DropdownMenuItem<String>(
                                            value: _courseId(course),
                                            child: Text(_courseName(course)),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: controller.selectCourse,
                                  ),
                                ),
                                _field(
                                  fieldWidth,
                                  "Class".tr,
                                  DropdownButtonFormField<String>(
                                    key: ValueKey(
                                      "gate-pass-class-${controller.selectedClassId.value}",
                                    ),
                                    initialValue:
                                        controller.selectedClassId.value.isEmpty
                                            ? null
                                            : controller.selectedClassId.value,
                                    isExpanded: true,
                                    decoration: _decoration(),
                                    hint: Text("Select Class".tr),
                                    items: controller.classOptions
                                        .map(
                                          (item) => DropdownMenuItem<String>(
                                            value: _classId(item),
                                            child: Text(_className(item)),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: controller.selectClass,
                                  ),
                                ),
                                _field(
                                  fieldWidth,
                                  "Room".tr,
                                  DropdownButtonFormField<String>(
                                    key: ValueKey(
                                      "gate-pass-room-${controller.selectedRoomNo.value}",
                                    ),
                                    initialValue:
                                        controller.selectedRoomNo.value.isEmpty
                                            ? null
                                            : controller.selectedRoomNo.value,
                                    isExpanded: true,
                                    decoration: _decoration(),
                                    hint: Text("Select Room".tr),
                                    items: controller.roomOptions
                                        .map(
                                          (room) => DropdownMenuItem<String>(
                                            value: room["roomNo"] as String,
                                            child: Text(
                                              room["roomNo"] as String,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: controller.selectRoom,
                                  ),
                                ),
                                _field(
                                  fieldWidth,
                                  "Student Name".tr,
                                  InkWell(
                                    onTap: controller.isStudentsLoading.value
                                        ? null
                                        : _showStudentLookup,
                                    child: InputDecorator(
                                      decoration: _decoration(
                                        hintText: controller
                                                .isStudentsLoading.value
                                            ? "Loading students...".tr
                                            : "Search student by name or ID".tr,
                                        suffixIcon:
                                            controller.isStudentsLoading.value
                                                ? const SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : const Icon(
                                                    Icons.search,
                                                    size: 20,
                                                  ),
                                      ),
                                      child: Text(
                                        _studentController.text.isEmpty
                                            ? "Select Student".tr
                                            : _studentController.text,
                                        style: TextStyle(
                                          color: _studentController.text.isEmpty
                                              ? Colors.grey.shade600
                                              : Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                _field(
                                  fieldWidth,
                                  "Reason".tr,
                                  DropdownButtonFormField<String>(
                                    initialValue:
                                        controller.reason.value.isEmpty
                                            ? null
                                            : controller.reason.value,
                                    isExpanded: true,
                                    decoration: _decoration(),
                                    hint: Text("Select".tr),
                                    items: reasons
                                        .map(
                                          (reason) => DropdownMenuItem<String>(
                                            value: reason,
                                            child: Text(reason.tr),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      controller.setReason(value);
                                      if (value != "Other") {
                                        controller.otherReason.value = "";
                                        _otherReasonController.clear();
                                      }
                                    },
                                  ),
                                ),
                                if (controller.reason.value == "Other")
                                  _field(
                                    fieldWidth,
                                    "Other Reason".tr,
                                    TextFormField(
                                      controller: _otherReasonController,
                                      decoration: _decoration(
                                        hintText: "Enter reason".tr,
                                      ),
                                      onChanged: (value) =>
                                          controller.otherReason.value = value,
                                    ),
                                  ),
                                _field(
                                  fieldWidth,
                                  "Time Duration".tr,
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _timeButton(
                                          label: _formatTime(_outTime),
                                          onTap: () =>
                                              _selectTime(isOutTime: true),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _timeButton(
                                          label: _formatTime(_returnTime),
                                          onTap: () =>
                                              _selectTime(isOutTime: false),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _field(
                                  fieldWidth,
                                  "Duration Period".tr,
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _dateButton(
                                          label: _dateLabel(
                                            controller.fromDate.value,
                                          ),
                                          hint: "From Date".tr,
                                          onTap: () => _selectDate(
                                            controller.fromDate.value,
                                            controller.setFromDate,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _dateButton(
                                          label: _dateLabel(
                                            controller.toDate.value,
                                          ),
                                          hint: "To Date".tr,
                                          onTap: () => _selectDate(
                                            controller.toDate.value,
                                            controller.setToDate,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _field(
                                  fieldWidth,
                                  "Gate pass QR code".tr,
                                  _qrPreview(),
                                ),
                                _field(
                                  fieldWidth,
                                  "Approved By".tr,
                                  TextFormField(
                                    controller: _approvedByController,
                                    readOnly: true,
                                    decoration: _decoration(),
                                  ),
                                ),
                                _field(
                                  fieldWidth,
                                  "Issue Date".tr,
                                  _dateButton(
                                    label:
                                        _dateLabel(controller.issueDate.value),
                                    hint: "Issue Date".tr,
                                    onTap: () => _selectDate(
                                      controller.issueDate.value,
                                      controller.setIssueDate,
                                    ),
                                  ),
                                ),
                                _field(
                                  fieldWidth,
                                  "Hijri Date".tr,
                                  TextFormField(
                                    initialValue: "—",
                                    readOnly: true,
                                    decoration: _decoration(),
                                  ),
                                ),
                                _field(
                                  contentWidth,
                                  "Notes".tr,
                                  TextFormField(
                                    controller: _notesController,
                                    minLines: 4,
                                    maxLines: 7,
                                    decoration: _decoration(
                                      hintText: "Add any notes...".tr,
                                    ),
                                    onChanged: (value) =>
                                        controller.notes.value = value,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton(
                              onPressed: () => Get.back(result: _hasSaved),
                              style: _buttonStyle(),
                              child: Text("Cancel".tr),
                            ),
                            FilledButton.icon(
                              onPressed: controller.isSaving.value
                                  ? null
                                  : _saveGatePass,
                              icon: controller.isSaving.value
                                  ? const SizedBox(
                                      height: 16,
                                      width: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.save_outlined),
                              label: Text(
                                (controller.isEditing ? "Update" : "Save").tr,
                              ),
                              style: _buttonStyle(),
                            ),
                            FilledButton.icon(
                              onPressed: controller.canPrint &&
                                      !controller.isPrinting.value
                                  ? _printGatePass
                                  : null,
                              icon: controller.isPrinting.value
                                  ? const SizedBox(
                                      height: 16,
                                      width: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.print_outlined),
                              label: Text("Print".tr),
                              style: _buttonStyle(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }

  Widget _buildLoadError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _initializeForm,
              style: _buttonStyle(),
              icon: const Icon(Icons.refresh),
              label: Text("Retry".tr),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message, style: TextStyle(color: Colors.red.shade800)),
    );
  }

  Widget _approvalBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xfffff8e1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        "This pass is pending Education Team approval. QR code and printing are disabled until approval."
            .tr,
        style: const TextStyle(color: Colors.brown),
      ),
    );
  }

  Widget _field(double width, String label, Widget child) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.blueGrey.shade700)),
          const SizedBox(height: 7),
          child,
        ],
      ),
    );
  }

  InputDecoration _decoration({String? hintText, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hintText,
      suffixIcon: suffixIcon,
      border: const OutlineInputBorder(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      isDense: true,
    );
  }

  Widget _timeButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return FilledButton(
      onPressed: onTap,
      style: _buttonStyle(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
          const Icon(Icons.access_time, size: 16),
        ],
      ),
    );
  }

  Widget _dateButton({
    required String label,
    required String hint,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: hint,
      child: FilledButton.icon(
        onPressed: onTap,
        style: _buttonStyle(),
        icon: const Icon(Icons.calendar_today, size: 16),
        label: Text(label, overflow: TextOverflow.ellipsis),
      ),
    );
  }

  String _dateLabel(DateTime? date) =>
      date == null ? "Select date".tr : DateFormat("dd-MM-yyyy").format(date);

  String _formatTime(TimeOfDay? time) => time?.format(context) ?? "--:-- --";

  TimeOfDay? _parseTime(String value) {
    if (value.isEmpty) return null;
    final pieces = value.split(":");
    if (pieces.length < 2) return null;
    final hour = int.tryParse(pieces[0]);
    final minute = int.tryParse(pieces[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatApiTime(TimeOfDay time) =>
      "${time.hour.toString().padLeft(2, '0')}:"
      "${time.minute.toString().padLeft(2, '0')}:00";

  Future<void> _selectTime({required bool isOutTime}) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: isOutTime
          ? (_outTime ?? TimeOfDay.now())
          : (_returnTime ?? TimeOfDay.now()),
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isOutTime) {
        _outTime = selected;
        controller.setOutTime(_formatApiTime(selected));
      } else {
        _returnTime = selected;
        controller.setReturnTime(_formatApiTime(selected));
      }
    });
  }

  Future<void> _selectDate(
    DateTime? initialDate,
    void Function(DateTime) onSelected,
  ) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected == null || !mounted) return;
    onSelected(selected);
  }

  Future<void> _showStudentLookup() async {
    var search = "";
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              final students = controller.studentOptions.where((student) {
                final name = controller.studentName(student).toLowerCase();
                final id = controller.studentId(student).toLowerCase();
                return search.isEmpty ||
                    name.contains(search.toLowerCase()) ||
                    id.contains(search.toLowerCase());
              }).toList();
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  MediaQuery.viewInsetsOf(context).bottom + 12,
                ),
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.65,
                  child: Column(
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          labelText: "Search student by name or ID".tr,
                          prefixIcon: const Icon(Icons.search),
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) =>
                            setSheetState(() => search = value.trim()),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: students.isEmpty
                            ? Center(
                                child: Text(
                                  "No students found for these filters.".tr,
                                ),
                              )
                            : ListView.separated(
                                itemCount: students.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final student = students[index];
                                  final id = controller.studentId(student);
                                  final room = student["roomNo"] ??
                                      student["room_no"] ??
                                      "";
                                  return ListTile(
                                    title: Text(
                                      controller.studentName(student),
                                    ),
                                    subtitle: Text(
                                      "${"Student ID".tr}: $id  •  "
                                      "${"Room".tr}: $room",
                                    ),
                                    onTap: () {
                                      controller.selectStudent(student);
                                      _studentController.text =
                                          controller.studentName(student);
                                      setState(() {});
                                      Navigator.pop(context);
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _qrPreview() {
    if (controller.canPrint) {
      return Column(
        children: [
          QrImageView(
            data: jsonEncode({"gatePassId": controller.gatePassId.value}),
            version: QrVersions.auto,
            size: 128,
            backgroundColor: const Color(0xffF1F5F9),
          ),
          const SizedBox(height: 8),
          Text(
            "Scan this QR code at the hostel gate.".tr,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600),
          ),
        ],
      );
    }

    return Container(
      width: 128,
      height: 128,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xffF1F5F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_2, size: 38, color: Colors.blueGrey.shade300),
          const SizedBox(height: 4),
          Text(
            controller.approvalStatus.value.trim().toLowerCase() ==
                    "pending_education"
                ? "Awaiting approval".tr
                : "Save to generate QR".tr,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey.shade600),
          ),
        ],
      ),
    );
  }

  Future<void> _saveGatePass() async {
    final saved = await controller.saveGatePass();
    if (!saved || !mounted) return;
    _hasSaved = true;
    _syncTextFields();
    setState(() {});
  }

  Future<void> _printGatePass() async {
    await controller.printGatePass(controller.currentPass);
  }

  String _courseId(Map<String, dynamic> course) =>
      (course["id"] ?? course["courseId"] ?? course["course_id"] ?? "")
          .toString();

  String _courseName(Map<String, dynamic> course) => (course["name"] ??
          course["courseName"] ??
          course["course_name"] ??
          course["label"] ??
          "")
      .toString();

  String _classId(Map<String, dynamic> item) =>
      (item["id"] ?? item["classId"] ?? item["class_id"] ?? "").toString();

  String _className(Map<String, dynamic> item) => (item["name"] ??
          item["className"] ??
          item["class_name"] ??
          item["label"] ??
          "")
      .toString();

  ButtonStyle _buttonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }
}
