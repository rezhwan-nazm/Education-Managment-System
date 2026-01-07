import 'package:get/get.dart';
import '../models/student.dart';
import '../controllers/student_controller.dart';

class SampleData {
  static List<Student> getSampleStudents() {
    return [
      Student(
        id: '1',
        name: 'Ahmed Hassan',
        email: 'ahmed.hassan@example.com',
        phone: '+92 300 1234567',
        rollNumber: 'IT-001',
        className: '3rd Year',
        dateOfAdmission: DateTime(2021, 9, 15),
        category: 'IT',
        subjects: [
          Subject(
            id: 's1',
            name: 'Data Structures',
            code: 'CS-201',
            credits: 3.0,
            instructor: 'Dr. Fatima Khan',
            grades: [
              Grade(
                assessmentName: 'Midterm',
                marks: 35,
                totalMarks: 40,
                gradeType: 'Midterm',
              ),
              Grade(
                assessmentName: 'Final',
                marks: 38,
                totalMarks: 50,
                gradeType: 'Final',
              ),
              Grade(
                assessmentName: 'Project',
                marks: 9,
                totalMarks: 10,
                gradeType: 'Project',
              ),
            ],
          ),
          Subject(
            id: 's2',
            name: 'Database Management',
            code: 'CS-202',
            credits: 3.0,
            instructor: 'Dr. Ali Raza',
            grades: [
              Grade(
                assessmentName: 'Quiz',
                marks: 18,
                totalMarks: 20,
                gradeType: 'Quiz',
              ),
              Grade(
                assessmentName: 'Final Exam',
                marks: 42,
                totalMarks: 50,
                gradeType: 'Final',
              ),
            ],
          ),
        ],
      ),
      Student(
        id: '2',
        name: 'Fatima Ali',
        email: 'fatima.ali@example.com',
        phone: '+92 300 9876543',
        rollNumber: 'DB-002',
        className: '2nd Year',
        dateOfAdmission: DateTime(2022, 9, 10),
        category: 'Database',
        subjects: [
          Subject(
            id: 's3',
            name: 'Advanced SQL',
            code: 'DB-101',
            credits: 4.0,
            instructor: 'Prof. Sara Ahmed',
            grades: [
              Grade(
                assessmentName: 'Assignment 1',
                marks: 19,
                totalMarks: 20,
                gradeType: 'Quiz',
              ),
              Grade(
                assessmentName: 'Midterm',
                marks: 36,
                totalMarks: 40,
                gradeType: 'Midterm',
              ),
              Grade(
                assessmentName: 'Final',
                marks: 48,
                totalMarks: 50,
                gradeType: 'Final',
              ),
            ],
          ),
        ],
      ),
      Student(
        id: '3',
        name: 'Muhammad Usman',
        email: 'musman@example.com',
        phone: '+92 321 5551234',
        rollNumber: 'NET-003',
        className: '3rd Year',
        dateOfAdmission: DateTime(2021, 8, 20),
        category: 'Network',
        subjects: [
          Subject(
            id: 's4',
            name: 'Network Security',
            code: 'NET-301',
            credits: 3.0,
            instructor: 'Dr. Hassan Khan',
            grades: [
              Grade(
                assessmentName: 'Lab Work',
                marks: 28,
                totalMarks: 30,
                gradeType: 'Quiz',
              ),
              Grade(
                assessmentName: 'Practical Exam',
                marks: 45,
                totalMarks: 50,
                gradeType: 'Final',
              ),
            ],
          ),
          Subject(
            id: 's5',
            name: 'Networking Fundamentals',
            code: 'NET-201',
            credits: 3.0,
            instructor: 'Eng. Bilal Ahmad',
            grades: [
              Grade(
                assessmentName: 'Quiz 1',
                marks: 17,
                totalMarks: 20,
                gradeType: 'Quiz',
              ),
              Grade(
                assessmentName: 'Quiz 2',
                marks: 19,
                totalMarks: 20,
                gradeType: 'Quiz',
              ),
              Grade(
                assessmentName: 'Final Exam',
                marks: 44,
                totalMarks: 50,
                gradeType: 'Final',
              ),
            ],
          ),
        ],
      ),
      Student(
        id: '4',
        name: 'Aisha Khan',
        email: 'aisha.khan@example.com',
        phone: '+92 300 4445555',
        rollNumber: 'IT-004',
        className: '2nd Year',
        dateOfAdmission: DateTime(2022, 9, 12),
        category: 'IT',
        subjects: [
          Subject(
            id: 's6',
            name: 'Web Development',
            code: 'IT-101',
            credits: 3.0,
            instructor: 'Mr. Karim Bashir',
            grades: [
              Grade(
                assessmentName: 'Coursework',
                marks: 38,
                totalMarks: 40,
                gradeType: 'Midterm',
              ),
              Grade(
                assessmentName: 'Final Project',
                marks: 47,
                totalMarks: 50,
                gradeType: 'Final',
              ),
            ],
          ),
        ],
      ),
      Student(
        id: '5',
        name: 'Omar Ibrahim',
        email: 'omar.ibrahim@example.com',
        phone: '+92 333 2223333',
        rollNumber: 'DB-005',
        className: '1st Year',
        dateOfAdmission: DateTime(2023, 9, 01),
        category: 'Database',
        subjects: [
          Subject(
            id: 's7',
            name: 'Database Design',
            code: 'DB-101',
            credits: 3.0,
            instructor: 'Dr. Nida Khan',
            grades: [
              Grade(
                assessmentName: 'Attendance',
                marks: 19,
                totalMarks: 20,
                gradeType: 'Attendance',
              ),
              Grade(
                assessmentName: 'Assignment',
                marks: 28,
                totalMarks: 30,
                gradeType: 'Quiz',
              ),
            ],
          ),
        ],
      ),
    ];
  }

  static Future<void> loadSampleData() async {
    final controller = Get.find<StudentController>();
    final students = getSampleStudents();
    for (var student in students) {
      controller.addStudent(student);
    }
  }
}
