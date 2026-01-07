class AttendanceRecord {
  final String id;
  final String studentId;
  final DateTime date;
  final bool isPresent;
  final String? remarks;

  AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.date,
    required this.isPresent,
    this.remarks,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'date': date.toIso8601String(),
      'isPresent': isPresent,
      'remarks': remarks,
    };
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] ?? '',
      studentId: json['studentId'] ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      isPresent: json['isPresent'] ?? false,
      remarks: json['remarks'],
    );
  }

  AttendanceRecord copyWith({
    String? id,
    String? studentId,
    DateTime? date,
    bool? isPresent,
    String? remarks,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      date: date ?? this.date,
      isPresent: isPresent ?? this.isPresent,
      remarks: remarks ?? this.remarks,
    );
  }
}

class StudentAttendance {
  final String studentId;
  final List<AttendanceRecord> records;

  StudentAttendance({required this.studentId, required this.records});

  double get attendancePercentage {
    if (records.isEmpty) return 0.0;
    final presentDays = records.where((r) => r.isPresent).length;
    return (presentDays / records.length) * 100;
  }

  int get totalDays => records.length;
  int get presentDays => records.where((r) => r.isPresent).length;
  int get absentDays => records.where((r) => !r.isPresent).length;

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'records': records.map((r) => r.toJson()).toList(),
    };
  }

  factory StudentAttendance.fromJson(Map<String, dynamic> json) {
    return StudentAttendance(
      studentId: json['studentId'] ?? '',
      records:
          (json['records'] as List?)
              ?.map((r) => AttendanceRecord.fromJson(r))
              .toList() ??
          [],
    );
  }
}
