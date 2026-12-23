import 'package:flutter_test/flutter_test.dart';
import 'package:my_new_app/app/controllers/warden/take_attendance_controller.dart';
import 'package:my_new_app/app/models/warden/take_attendance_model.dart';

void main() {
  test('cycles status markers through all Warden attendance statuses', () {
    final controller = TakeAttendanceController();
    final student = StudentAttendanceModel(
      hostelAdmissionId: 'admission-1',
      roomId: 'room-1',
      studentId: 'student-1',
      rollNo: 'S-1',
      studentName: 'Test Student',
      roomNo: 'G1',
      bedNo: '1',
    );
    controller.students.add(student);

    expect(student.status, 'Present');
    controller.cycleAttendanceStatus(student);
    expect(student.status, 'Absent');
    controller.cycleAttendanceStatus(student);
    expect(student.status, 'Leave');
    controller.cycleAttendanceStatus(student);
    expect(student.status, 'Out Pass');
    controller.cycleAttendanceStatus(student);
    expect(student.status, 'Present');
    expect(controller.presentCount, 1);
  });
}
