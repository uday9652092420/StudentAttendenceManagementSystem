import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_new_app/app/custome_widgets/app_language_switcher.dart';
import 'package:my_new_app/app/routes/app_routes.dart';

class WardenGatePassDashboardView extends StatefulWidget {
  const WardenGatePassDashboardView({super.key});

  @override
  State<WardenGatePassDashboardView> createState() =>
      _WardenGatePassDashboardViewState();
}

class _WardenGatePassDashboardViewState
    extends State<WardenGatePassDashboardView> {
  final TextEditingController _searchController = TextEditingController();
  String _status = "Active";

  @override
  void dispose() {
    _searchController.dispose();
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
          "Gate Pass Issue – Hostel".tr,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [AppLanguageSwitcher()],
      ),
      body: SafeArea(
        child: LayoutBuilder(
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
                            onPressed: () =>
                                Get.toNamed(Routes.wardenGatePassCreate),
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
                          _summaryCard(width, "Gate Pass Issue – Hostel", "0"),
                          _summaryCard(width, "Pending", "0"),
                          _summaryCard(width, "Printed", "0"),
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
                                  controller: _searchController,
                                  decoration: InputDecoration(
                                    prefixIcon:
                                        const Icon(Icons.search, size: 20),
                                    hintText:
                                        "Search name, room or pass no...".tr,
                                    border: const OutlineInputBorder(),
                                    isDense: true,
                                  ),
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
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xfffffbe6),
                          border: Border.all(color: const Color(0xfff0e9c7)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text("No records yet.".tr),
                      ),
                      const SizedBox(height: 18),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Container(
                          width: width > 700 ? width : 700,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xfff8fafc),
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              _tableHeading("Gate Pass No".tr),
                              _tableHeading("Student Name".tr),
                              _tableHeading("Room".tr),
                              _tableHeading("Reason".tr),
                              _tableHeading("Issue Date".tr),
                              _tableHeading("Print Status".tr),
                              _tableHeading("Actions".tr),
                            ],
                          ),
                        ),
                      ),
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

  Widget _tableHeading(String label) {
    return Expanded(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w500),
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
}
