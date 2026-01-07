import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/attendance.dart';
import '../views/widgets/custom_snackbar.dart';

class AttendanceController extends GetxController {
  final attendance = <String, StudentAttendance>{}.obs;
  final storage = GetStorage('EducationAppStorage');
  static const String storageKey = 'attendance';

  @override
  void onInit() {
    super.onInit();
    loadAttendance();
  }

  void loadAttendance() {
    try {
      final attendanceData = storage.read(storageKey);
      if (attendanceData != null && attendanceData is Map) {
        attendance.value = {};
        attendanceData.forEach((key, value) {
          attendance[key] = StudentAttendance.fromJson(
            Map<String, dynamic>.from(value),
          );
        });
      }
    } catch (e) {
      CustomSnackbar.showError(
        title: 'Error',
        message: 'Failed to load attendance: $e',
      );
    }
  }

  void saveAttendance() {
    try {
      final data = <String, dynamic>{};
      attendance.forEach((key, value) {
        data[key] = value.toJson();
      });
      storage.write(storageKey, data);
    } catch (e) {
      CustomSnackbar.showError(
        title: 'Error',
        message: 'Failed to save attendance: $e',
      );
    }
  }

  StudentAttendance getStudentAttendance(String studentId) {
    if (attendance.containsKey(studentId)) {
      return attendance[studentId]!;
    }
    // Create new attendance record if doesn't exist
    final newAttendance = StudentAttendance(studentId: studentId, records: []);
    attendance[studentId] = newAttendance;
    saveAttendance();
    return newAttendance;
  }

  void markAttendance(
    String studentId,
    DateTime date,
    bool isPresent, {
    String? remarks,
  }) {
    final studentAttendance = getStudentAttendance(studentId);

    // Check if record already exists for this date
    final existingIndex = studentAttendance.records.indexWhere(
      (r) => isSameDay(r.date, date),
    );

    final record = AttendanceRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      studentId: studentId,
      date: date,
      isPresent: isPresent,
      remarks: remarks,
    );

    if (existingIndex != -1) {
      // Update existing record
      studentAttendance.records[existingIndex] = record;
    } else {
      // Add new record
      studentAttendance.records.add(record);
    }

    // Sort by date descending
    studentAttendance.records.sort((a, b) => b.date.compareTo(a.date));

    attendance[studentId] = studentAttendance;
    saveAttendance();
    CustomSnackbar.showSuccess(
      title: 'Success',
      message: 'Attendance marked successfully',
    );
  }

  void deleteAttendanceRecord(String studentId, String recordId) {
    final studentAttendance = attendance[studentId];
    if (studentAttendance != null) {
      studentAttendance.records.removeWhere((r) => r.id == recordId);
      attendance[studentId] = studentAttendance;
      saveAttendance();
      CustomSnackbar.showSuccess(
        title: 'Success',
        message: 'Record deleted successfully',
      );
    }
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<AttendanceRecord> getMonthlyAttendance(
    String studentId,
    int month,
    int year,
  ) {
    final studentAttendance = getStudentAttendance(studentId);
    return studentAttendance.records
        .where((r) => r.date.month == month && r.date.year == year)
        .toList();
  }

  double getMonthlyAttendancePercentage(String studentId, int month, int year) {
    final records = getMonthlyAttendance(studentId, month, year);
    if (records.isEmpty) return 0.0;
    final presentDays = records.where((r) => r.isPresent).length;
    return (presentDays / records.length) * 100;
  }
}
