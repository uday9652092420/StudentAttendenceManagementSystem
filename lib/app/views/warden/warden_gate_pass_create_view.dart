import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:my_new_app/app/custome_widgets/app_language_switcher.dart';

class WardenGatePassCreateView extends StatefulWidget {
  const WardenGatePassCreateView({super.key});

  @override
  State<WardenGatePassCreateView> createState() =>
      _WardenGatePassCreateViewState();
}

class _WardenGatePassCreateViewState extends State<WardenGatePassCreateView> {
  final TextEditingController _studentController = TextEditingController();
  final TextEditingController _roomController = TextEditingController();
  final TextEditingController _courseController = TextEditingController();
  final TextEditingController _approvedByController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _reason;
  DateTime? _issueDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  @override
  void dispose() {
    _studentController.dispose();
    _roomController.dispose();
    _courseController.dispose();
    _approvedByController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        title: Text(
          "Create Gate Pass".tr,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [AppLanguageSwitcher()],
      ),
      body: SafeArea(
        child: LayoutBuilder(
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
                                  initialValue: "Generated when saved".tr,
                                  readOnly: true,
                                  decoration: _decoration(),
                                ),
                              ),
                              _field(
                                fieldWidth,
                                "Student Name".tr,
                                InkWell(
                                  onTap: _showStudentLookup,
                                  child: InputDecorator(
                                    decoration: _decoration(
                                      hintText:
                                          "Search student by name or ID".tr,
                                      suffixIcon:
                                          const Icon(Icons.search, size: 20),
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
                                "Room".tr,
                                TextFormField(
                                  controller: _roomController,
                                  readOnly: true,
                                  decoration: _decoration(),
                                ),
                              ),
                              _field(
                                fieldWidth,
                                "Course".tr,
                                TextFormField(
                                  controller: _courseController,
                                  readOnly: true,
                                  decoration: _decoration(),
                                ),
                              ),
                              _field(
                                fieldWidth,
                                "Reason".tr,
                                DropdownButtonFormField<String>(
                                  initialValue: _reason,
                                  isExpanded: true,
                                  decoration: _decoration(),
                                  hint: Text("Select".tr),
                                  items: [
                                    "Personal",
                                    "Medical",
                                    "Family visit",
                                    "Other",
                                  ]
                                      .map(
                                        (reason) => DropdownMenuItem(
                                          value: reason,
                                          child: Text(reason.tr),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) =>
                                      setState(() => _reason = value),
                                ),
                              ),
                              _field(
                                fieldWidth,
                                "Time Duration".tr,
                                Row(
                                  children: [
                                    Expanded(
                                      child: _timeButton(
                                        label: _formatTime(_startTime),
                                        onTap: () => _selectTime(isStart: true),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _timeButton(
                                        label: _formatTime(_endTime),
                                        onTap: () =>
                                            _selectTime(isStart: false),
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
                                  decoration: _decoration(),
                                ),
                              ),
                              _field(
                                fieldWidth,
                                "Issue Date".tr,
                                FilledButton.icon(
                                  onPressed: _selectIssueDate,
                                  icon: const Icon(Icons.calendar_today),
                                  label: Text(
                                    _issueDate == null
                                        ? "Select date".tr
                                        : DateFormat("dd/MM/yyyy")
                                            .format(_issueDate!),
                                  ),
                                  style: _buttonStyle(),
                                ),
                              ),
                              _field(
                                fieldWidth,
                                "Hijri Date".tr,
                                TextFormField(
                                  initialValue:
                                      "Available after API integration".tr,
                                  readOnly: true,
                                  decoration: _decoration(),
                                ),
                              ),
                              _field(
                                contentWidth,
                                "Notes".tr,
                                TextFormField(
                                  controller: _notesController,
                                  minLines: 5,
                                  maxLines: 7,
                                  decoration: _decoration(
                                    hintText: "Add any notes...".tr,
                                  ),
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
                            onPressed: () => Get.back(),
                            style: _buttonStyle(),
                            child: Text("Cancel".tr),
                          ),
                          FilledButton.icon(
                            onPressed: () => _showApiPendingMessage(
                              "Saving gate passes will be enabled after API integration."
                                  .tr,
                            ),
                            icon: const Icon(Icons.save_outlined),
                            label: Text("Save".tr),
                            style: _buttonStyle(),
                          ),
                          FilledButton.icon(
                            onPressed: () => _showApiPendingMessage(
                              "Printing will be enabled after API integration."
                                  .tr,
                            ),
                            icon: const Icon(Icons.print_outlined),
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
        ),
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
          Flexible(
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
          const Icon(Icons.access_time, size: 16),
        ],
      ),
    );
  }

  String _formatTime(TimeOfDay? time) => time?.format(context) ?? "--:-- --";

  ButtonStyle _buttonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Widget _qrPreview() {
    return Column(
      children: [
        Container(
          width: 112,
          height: 112,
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
                "No QR yet".tr,
                style: TextStyle(color: Colors.blueGrey.shade500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "QR code will be available after saving.".tr,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600),
        ),
      ],
    );
  }

  Future<void> _selectTime({required bool isStart}) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: isStart
          ? (_startTime ?? TimeOfDay.now())
          : (_endTime ?? TimeOfDay.now()),
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startTime = selected;
      } else {
        _endTime = selected;
      }
    });
  }

  Future<void> _selectIssueDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _issueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (selected == null || !mounted) return;
    setState(() => _issueDate = selected);
  }

  Future<void> _showStudentLookup() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.viewInsetsOf(context).bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: "Search student by name or ID".tr,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Student records will appear after API integration.".tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.blueGrey.shade600),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showApiPendingMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
