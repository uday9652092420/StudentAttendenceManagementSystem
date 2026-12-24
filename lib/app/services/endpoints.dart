class EndPoints {
  // Auth
  static const apipostlogin = 'user-master/auth/login';
  static const roleMaster = 'role-master';

  // Gate Pass
  static const getGatePassDetails = 'hostel-in-out-movements/gate-pass-id/';
  static const gatePassIssue = 'gate-pass-issue';
  static const nextGatePassNumber = 'gate-pass-issue/next-number';
  static const hostelFloorStudents = 'hostel-student-attendance/floor/students';

  // Create Movement
  static const saveMovement = 'hostel-in-out-movements';
  static const searchGatePasses =
      'hostel-in-out-movements/gate-pass/search';

  // Warden attendance
  static const saveAttendance = "hostel-student-attendance";

  // Get/Update Movement
  static const updateMovement = 'hostel-in-out-movements';

  // Hostel
  static const hostelblocksstructure = "hostel-rooms/blocks-structure";
  static const hostelFloorAttendance =
      "hostel-student-attendance/session/by-filter";
  static const floorwisestudents = "hostel-student-attendance/floor/students";

  // Students
  static const getStudents = "students/master";

  // Masjid Attendance
  static const saveMasjidAttendance = "masjid-attendance";
  static const masjidAttendanceCourses = "courses/dropdown/all";
  static const masjidAttendanceClassesByCourse = "classes/dropdown/by-course";
  static const masjidAttendanceSessions = "masjid-attendance";

  // Kitchen
  static const kitchenStudentByQr = "kitchen-meal-forecast/qr/student/";
  static const kitchenDashboard = "kitchen-meal-forecast/dashboard";
  static const kitchenStudents = "kitchen-meal-forecast/students";
  static const kitchenForecast = "kitchen-meal-forecast/forecast";
  static const kitchenCheckIn = "kitchen-meal-forecast/check-in";

  static const sponsorDashboard = "sponsor-dashboard";
  static const String staffAttendanceSessions =
      "staff-period-attendance/sessions";
  static const String staffAttendanceCurrentSession =
      "staff-period-attendance/sessions/current";
  static const String staffAttendanceStudentAttendance =
      "staff-period-attendance/sessions";

  static const String staffAttendanceCheckIn =
      "staff-period-attendance/sessions/check-in";
  static const String staffAttendanceSessionHistory =
      "staff-period-attendance/sessions/history";
}
