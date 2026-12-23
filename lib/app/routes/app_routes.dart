abstract class Routes {
  static const splash = '/';

  static const langeSelection = '/lange_selection';

  static const login = '/login';

  static const dashboard = '/dashboard_view';
  static const String staffAttendanceSession = '/staff-attendance-session';
  static const String staffAttendanceDetails = '/staff-attendance-details';
  static const String staffAttendanceHistory = '/staff-attendance-history';
  static const String staffAttendanceConfirmCheckout =
      '/staff-attendance-confirm-checkout';
  static const String staffAttendanceBlocked = '/staff-attendance-blocked';
  static const otpPage = '/otp_view_page';
  static const mealCheckin = "/meal_checkin_view";

  static const studentAttendance = '/studentattendance_view';
  static const securityDashboard = "/security-dashboard";
  static const addMovement = "/add-movement";
  static const WARDEN_ATTENDANCE = '/warden_attendance_dashboard_view';
  static const takeAttendance = '/take-attendance_view';
  static const messDashboard = "/mess-dashboard_view";
  // Add this
  static const kitchenDashboard = "/kitchen-dashboard";
  static const masjidDashboard = "/masjid-dashboard";
  static const sponsorDashboard = "/sponsor-dashboard";
  static const multiRoleUserDashboard = "/multi-role-user-dashboard";
  static const wardenModules = "/warden-modules";
  static const wardenGatePassDashboard = "/warden-gate-pass";
  static const wardenGatePassCreate = "/warden-gate-pass/create";
}
