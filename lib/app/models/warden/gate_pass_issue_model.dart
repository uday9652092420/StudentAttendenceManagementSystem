class GatePassIssueModel {
  const GatePassIssueModel({
    required this.id,
    required this.gatePassNo,
    required this.hostelAdmissionId,
    required this.studentId,
    required this.studentName,
    required this.roomNo,
    required this.courseName,
    required this.className,
    required this.reason,
    required this.otherReason,
    required this.outTime,
    required this.returnTime,
    required this.issueDate,
    required this.fromDate,
    required this.toDate,
    required this.notes,
    required this.approvedBy,
    required this.approvalStatus,
    required this.printed,
    this.courseId = "",
    this.classId = "",
  });

  final String id;
  final String gatePassNo;
  final String hostelAdmissionId;
  final String studentId;
  final String studentName;
  final String roomNo;
  final String courseId;
  final String courseName;
  final String classId;
  final String className;
  final String reason;
  final String otherReason;
  final String outTime;
  final String returnTime;
  final String issueDate;
  final String fromDate;
  final String toDate;
  final String notes;
  final String approvedBy;
  final String approvalStatus;
  final bool printed;

  bool get isPendingEducation =>
      approvalStatus.trim().toLowerCase() == "pending_education";

  factory GatePassIssueModel.fromJson(Map<dynamic, dynamic> json) {
    String read(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      }
      return "";
    }

    final printStatus =
        read(["printStatus", "print_status", "status"]).toLowerCase();
    final printedValue =
        json["printed"] ?? json["isPrinted"] ?? json["is_printed"];

    return GatePassIssueModel(
      id: read(["id", "gatePassId", "gate_pass_id"]),
      gatePassNo: read(["gatePassNo", "gate_pass_no"]),
      hostelAdmissionId: read(["hostelAdmissionId", "hostel_admission_id"]),
      studentId: read(["studentId", "student_id"]),
      studentName: read(["studentName", "student_name"]),
      roomNo: read(["roomNo", "room_no"]),
      courseId: read(["courseId", "course_id"]),
      courseName: read(["courseName", "course_name"]),
      classId: read(["classId", "class_id"]),
      className: read(["className", "class_name"]),
      reason: read(["reason"]),
      otherReason: read(["otherReason", "other_reason"]),
      outTime: read(["outTime", "out_time"]),
      returnTime: read(["returnTime", "return_time"]),
      issueDate: read(["issueDate", "issue_date"]),
      fromDate: read(["fromDate", "from_date"]),
      toDate: read(["toDate", "to_date"]),
      notes: read(["notes"]),
      approvedBy: read(["approvedBy", "approved_by"]),
      approvalStatus: read(["approvalStatus", "approval_status"]).isEmpty
          ? "approved"
          : read(["approvalStatus", "approval_status"]),
      printed: printedValue == true ||
          printStatus == "printed" ||
          read(["printedAt", "printed_at"]).isNotEmpty,
    );
  }

  GatePassIssueModel copyWith({bool? printed}) {
    return GatePassIssueModel(
      id: id,
      gatePassNo: gatePassNo,
      hostelAdmissionId: hostelAdmissionId,
      studentId: studentId,
      studentName: studentName,
      roomNo: roomNo,
      courseId: courseId,
      courseName: courseName,
      classId: classId,
      className: className,
      reason: reason,
      otherReason: otherReason,
      outTime: outTime,
      returnTime: returnTime,
      issueDate: issueDate,
      fromDate: fromDate,
      toDate: toDate,
      notes: notes,
      approvedBy: approvedBy,
      approvalStatus: approvalStatus,
      printed: printed ?? this.printed,
    );
  }
}
