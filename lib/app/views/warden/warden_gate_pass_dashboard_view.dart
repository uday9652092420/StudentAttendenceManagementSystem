import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/controllers/warden/gate_pass_issue_controller.dart';
import 'package:my_new_app/app/custome_widgets/app_language_switcher.dart';
import 'package:my_new_app/app/models/warden/gate_pass_issue_model.dart';
import 'package:my_new_app/app/routes/app_routes.dart';

class WardenGatePassDashboardView extends StatefulWidget {
  const WardenGatePassDashboardView({super.key});

  @override
  State<WardenGatePassDashboardView> createState() =>
      _WardenGatePassDashboardViewState();
}

class _WardenGatePassDashboardViewState
    extends State<WardenGatePassDashboardView> {
  final GatePassIssueController controller = Get.find();
  String _search = "";
  String _status = "Active";

  @override
  void initState() {
    super.initState();
    controller.loadGatePasses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        title: Text(
          "Gate Pass Issue – Hostel".tr,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [AppLanguageSwitcher()],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isListLoading.value && controller.gatePasses.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.listError.isNotEmpty &&
              controller.gatePasses.isEmpty) {
            return _buildError();
          }

          final passes = _filteredPasses();
          return LayoutBuilder(
            builder: (context, constraints) {
              final width =
                  (constraints.maxWidth - 32).clamp(0.0, 1100.0).toDouble();
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          runSpacing: 12,
                          children: [
                            SizedBox(
                              width: width > 520 ? width - 210 : width,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Gate Pass Issue – Hostel".tr,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Create, print and manage gate passes for hostel residents."
                                        .tr,
                                    style: TextStyle(
                                      color: Colors.blueGrey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.icon(
                              onPressed: _createGatePass,
                              icon: const Icon(Icons.add),
                              label: Text("Create Gate Pass".tr),
                              style: _buttonStyle(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _summaryCard(
                              width,
                              "Gate Pass Issue – Hostel",
                              controller.gatePasses.length.toString(),
                            ),
                            _summaryCard(
                              width,
                              "Pending",
                              controller.pendingCount.toString(),
                            ),
                            _summaryCard(
                              width,
                              "Printed",
                              controller.printedCount.toString(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Card(
                          color: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SizedBox(
                                  width: width > 660 ? width - 390 : width,
                                  child: TextField(
                                    decoration: InputDecoration(
                                      prefixIcon:
                                          const Icon(Icons.search, size: 20),
                                      hintText:
                                          "Search name, room or pass no...".tr,
                                      border: const OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    onChanged: (value) =>
                                        setState(() => _search = value.trim()),
                                  ),
                                ),
                                SizedBox(
                                  width: width > 660 ? 150 : width / 2 - 18,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _status,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    items: [
                                      "Active",
                                      "Pending",
                                      "Printed",
                                      "All",
                                    ]
                                        .map(
                                          (status) => DropdownMenuItem(
                                            value: status,
                                            child: Text(status.tr),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      if (value != null) {
                                        setState(() => _status = value);
                                      }
                                    },
                                  ),
                                ),
                                FilledButton.icon(
                                  onPressed: () => setState(() {}),
                                  icon: const Icon(Icons.filter_list),
                                  label: Text("Apply Filters".tr),
                                  style: _buttonStyle(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (controller.listError.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _errorBanner(controller.listError.value),
                        ],
                        const SizedBox(height: 18),
                        if (passes.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xfffffbe6),
                              border:
                                  Border.all(color: const Color(0xfff0e9c7)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              controller.gatePasses.isEmpty
                                  ? "No records yet.".tr
                                  : "No gate passes match these filters.".tr,
                            ),
                          )
                        else
                          _buildPassTable(passes, width),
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

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(controller.listError.value, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: controller.loadGatePasses,
              icon: const Icon(Icons.refresh),
              label: Text("Retry".tr),
              style: _buttonStyle(),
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

  List<GatePassIssueModel> _filteredPasses() {
    final query = _search.toLowerCase();
    return controller.gatePasses.where((pass) {
      final matchesQuery = query.isEmpty ||
          pass.gatePassNo.toLowerCase().contains(query) ||
          pass.studentName.toLowerCase().contains(query) ||
          pass.roomNo.toLowerCase().contains(query);
      if (!matchesQuery) return false;
      switch (_status) {
        case "Pending":
          return pass.isPendingEducation;
        case "Printed":
          return pass.printed;
        case "Active":
          return !pass.isPendingEducation && !pass.printed;
        default:
          return true;
      }
    }).toList();
  }

  Widget _buildPassTable(List<GatePassIssueModel> passes, double width) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: width > 900 ? width : 900,
        child: DataTable(
          columns: [
            DataColumn(label: Text("Gate Pass No".tr)),
            DataColumn(label: Text("Student Name".tr)),
            DataColumn(label: Text("Room".tr)),
            DataColumn(label: Text("Reason".tr)),
            DataColumn(label: Text("Issue Date".tr)),
            DataColumn(label: Text("Print Status".tr)),
            DataColumn(label: Text("Actions".tr)),
          ],
          rows: passes.map((pass) {
            return DataRow(
              cells: [
                DataCell(Text(pass.gatePassNo)),
                DataCell(Text(pass.studentName)),
                DataCell(Text(pass.roomNo)),
                DataCell(Text(pass.otherReason.isEmpty
                    ? pass.reason
                    : "${pass.reason}: ${pass.otherReason}")),
                DataCell(Text(pass.issueDate)),
                DataCell(Text(_statusText(pass))),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: "Edit".tr,
                        onPressed: () => _editGatePass(pass),
                        icon:
                            const Icon(Icons.edit_outlined, color: Colors.blue),
                      ),
                      IconButton(
                        tooltip: "Print".tr,
                        onPressed: pass.isPendingEducation
                            ? null
                            : () => controller.printGatePass(pass),
                        icon: const Icon(
                          Icons.print_outlined,
                          color: Colors.blue,
                        ),
                      ),
                      IconButton(
                        tooltip: "Archive".tr,
                        onPressed: () => _confirmArchive(pass),
                        icon: const Icon(
                          Icons.archive_outlined,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  String _statusText(GatePassIssueModel pass) {
    if (pass.isPendingEducation) return "Pending Education Approval".tr;
    return pass.printed ? "Printed".tr : "Active".tr;
  }

  Widget _summaryCard(double width, String title, String value) {
    final cardWidth = width > 700 ? (width - 24) / 3 : (width - 12) / 2;
    return SizedBox(
      width: cardWidth,
      child: Card(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title.tr, style: TextStyle(color: Colors.blueGrey.shade600)),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 22)),
            ],
          ),
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Future<void> _createGatePass() async {
    final saved = await Get.toNamed(Routes.wardenGatePassCreate);
    if (saved == true) await controller.loadGatePasses();
  }

  Future<void> _editGatePass(GatePassIssueModel pass) async {
    final saved = await Get.toNamed(
      Routes.wardenGatePassCreate,
      arguments: {"gatePassId": pass.id},
    );
    if (saved == true) await controller.loadGatePasses();
  }

  Future<void> _confirmArchive(GatePassIssueModel pass) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text("Archive gate pass?".tr),
        content: Text(
          "This will remove ${pass.gatePassNo} from the active gate-pass list."
              .tr,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text("Cancel".tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            style: _buttonStyle(),
            child: Text("Archive".tr),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.archiveGatePass(pass);
  }
}
