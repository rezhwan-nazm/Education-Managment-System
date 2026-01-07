import 'package:flutter/foundation.dart';

class Student {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String rollNumber;
  final String className;
  final List<Subject> subjects;
  final DateTime dateOfAdmission;
  final String profileImage;
  final String category; // IT, Database, Network

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.rollNumber,
    required this.className,
    required this.subjects,
    required this.dateOfAdmission,
    this.profileImage = '',
    this.category = 'IT',
  });

  double get cgpa {
    if (subjects.isEmpty) return 0.0;
    double total = subjects.fold(0.0, (sum, subject) => sum + subject.gpa);
    return total / subjects.length;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'rollNumber': rollNumber,
      'className': className,
      'subjects': subjects.map((s) => s.toJson()).toList(),
      'dateOfAdmission': dateOfAdmission.toIso8601String(),
      'profileImage': profileImage,
      'category': category,
    };
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    try {
      return Student(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        rollNumber: json['rollNumber']?.toString() ?? '',
        className: json['className']?.toString() ?? '',
        subjects:
            (json['subjects'] as List?)
                ?.where((s) => s != null)
                .map((s) => Subject.fromJson(s))
                .toList() ??
            [],
        dateOfAdmission: json['dateOfAdmission'] != null
            ? DateTime.tryParse(json['dateOfAdmission'].toString()) ??
                  DateTime.now()
            : DateTime.now(),
        profileImage: json['profileImage']?.toString() ?? '',
        category: json['category']?.toString() ?? 'Regular',
      );
    } catch (e, stackTrace) {
      debugPrint('Error parsing student: $e');
      debugPrint('JSON that failed: $json');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  Student copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? rollNumber,
    String? className,
    List<Subject>? subjects,
    DateTime? dateOfAdmission,
    String? profileImage,
    String? category,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      rollNumber: rollNumber ?? this.rollNumber,
      className: className ?? this.className,
      subjects: subjects ?? this.subjects,
      dateOfAdmission: dateOfAdmission ?? this.dateOfAdmission,
      profileImage: profileImage ?? this.profileImage,
      category: category ?? this.category,
    );
  }
}

class Subject {
  final String id;
  final String name;
  final String code;
  final double credits;
  final List<Grade> grades;
  final String instructor;

  Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.credits,
    required this.grades,
    required this.instructor,
  });

  double get gpa {
    if (grades.isEmpty) return 0.0;
    double total = grades.fold(0.0, (sum, grade) => sum + grade.gradePoint);
    return total / grades.length;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'credits': credits,
      'grades': grades.map((g) => g.toJson()).toList(),
      'instructor': instructor,
    };
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      code: json['code']?.toString() ?? '',
      credits: double.tryParse(json['credits']?.toString() ?? '0') ?? 0.0,
      grades:
          (json['grades'] as List?)?.map((g) => Grade.fromJson(g)).toList() ??
          [],
      instructor: json['instructor'] ?? '',
    );
  }

  Subject copyWith({
    String? id,
    String? name,
    String? code,
    double? credits,
    List<Grade>? grades,
    String? instructor,
  }) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      credits: credits ?? this.credits,
      grades: grades ?? this.grades,
      instructor: instructor ?? this.instructor,
    );
  }
}

class Grade {
  final String assessmentName;
  final double marks;
  final double totalMarks;
  final String gradeType; // Attendance, Quiz, Midterm, Final, Project

  Grade({
    required this.assessmentName,
    required this.marks,
    required this.totalMarks,
    required this.gradeType,
  });

  double get percentage => (marks / totalMarks) * 100;

  double get gradePoint {
    if (percentage >= 90) return 4.0;
    if (percentage >= 80) return 3.5;
    if (percentage >= 70) return 3.0;
    if (percentage >= 60) return 2.5;
    if (percentage >= 50) return 2.0;
    return 0.0;
  }

  String get letterGrade {
    if (percentage >= 90) return 'A';
    if (percentage >= 80) return 'B';
    if (percentage >= 70) return 'C';
    if (percentage >= 60) return 'D';
    if (percentage >= 50) return 'E';
    return 'F';
  }

  Map<String, dynamic> toJson() {
    return {
      'assessmentName': assessmentName,
      'marks': marks,
      'totalMarks': totalMarks,
      'gradeType': gradeType,
    };
  }

  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      assessmentName: json['assessmentName'] ?? '',
      marks: double.tryParse(json['marks']?.toString() ?? '0') ?? 0.0,
      totalMarks: double.tryParse(json['totalMarks']?.toString() ?? '0') ?? 0.0,
      gradeType: json['gradeType'] ?? 'Quiz',
    );
  }
}
