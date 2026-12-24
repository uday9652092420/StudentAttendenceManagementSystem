class GatePassDetailsModel {
  String? gatePassId;
  String? hostelAdmissionId;
  String? studentId;

  String? outConfirmedAt;
  String? returnConfirmedAt;
  String? studentName;
  String? roomNo;
  String? courseName;
  String? className;
  String? gatePassNo;
  String? reason;
  String? approvedBy;
  String? issueDate;
  String? fromDate;
  String? toDate;
  String? returnTime;

  String? photoPath;

  bool? movementExists;
  String? movementId;

  bool? outConfirmed;
  String? outSecurityGuard;

  bool? returnConfirmed;
  String? returnSecurityGuard;

  GatePassDetailsModel({
    this.gatePassId,
    this.hostelAdmissionId,
    this.studentId,
    this.studentName,
    this.roomNo,
    this.courseName,
    this.className,
    this.gatePassNo,
    this.reason,
    this.approvedBy,
    this.issueDate,
    this.fromDate,
    this.toDate,
    this.returnTime,
    this.photoPath,
    this.movementExists,
    this.movementId,
    this.outConfirmed,
    this.outSecurityGuard,
    this.returnConfirmed,
    this.returnSecurityGuard,
    this.outConfirmedAt,
    this.returnConfirmedAt,
  });

  GatePassDetailsModel.fromJson(Map<String, dynamic> json) {
    dynamic read(List<String> keys) {
      for (final key in keys) {
        if (json[key] != null) return json[key];
      }
      return null;
    }

    gatePassId = read(["gate_pass_id", "gatePassId"])?.toString();
    hostelAdmissionId =
        read(["hostel_admission_id", "hostelAdmissionId"])?.toString();
    studentId = read(["student_id", "studentId"])?.toString();
    studentName = read(["student_name", "studentName"])?.toString();
    roomNo = read(["room_no", "roomNo"])?.toString();
    courseName = read(["course_name", "courseName"])?.toString();
    className = read(["class_name", "className"])?.toString();
    gatePassNo = read(["gate_pass_no", "gatePassNo"])?.toString();
    reason = read(["reason"])?.toString();
    approvedBy = read(["approved_by", "approvedBy"])?.toString();
    issueDate = read(["issue_date", "issueDate"])?.toString();
    fromDate = read(["from_date", "fromDate"])?.toString();
    toDate = read(["to_date", "toDate"])?.toString();
    returnTime = read(["return_time", "returnTime"])?.toString();
    photoPath = read(["photo_path", "photoPath"])?.toString();

    movementExists = json["movement_exists"] ?? false;
    movementId = json["movement_id"]?.toString();

    outConfirmed = json["out_confirmed"] ?? json["outConfirmed"] ?? false;

    returnConfirmed =
        json["return_confirmed"] ?? json["returnConfirmed"] ?? false;

    outSecurityGuard = json["out_security_guard"] ?? json["outSecurityGuard"];

    returnSecurityGuard =
        json["return_security_guard"] ?? json["returnSecurityGuard"];

    outConfirmedAt = json["out_confirmed_at"] ?? json["outConfirmedAt"];

    returnConfirmedAt =
        json["return_confirmed_at"] ?? json["returnConfirmedAt"];
  }
}
