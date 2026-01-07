import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../models/student.dart';
import '../../routes/app_routes.dart';
import '../widgets/premium_components.dart';
import 'dart:io';

class StudentDetailsScreen extends StatelessWidget {
  StudentDetailsScreen({super.key});

  final controller = Get.find<StudentController>();
  final String studentId = Get.arguments as String;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GetX<StudentController>(
      builder: (ctrl) {
        final student = ctrl.getStudentById(studentId);

        if (student == null) {
          return PremiumScaffold(
            appBar: const PremiumAppBar(title: 'Student Not Found'),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Student profile could not be loaded.',
                    style: GoogleFonts.inter(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            ),
          );
        }

        return PremiumScaffold(
          appBar: PremiumAppBar(
            title: 'Student Profile',
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : ThemeController.primaryPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.edit_note_rounded,
                    color: ThemeController.primaryPurple,
                  ),
                  onPressed: () =>
                      Get.toNamed(Routes.addStudent, arguments: student),
                ),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => controller.loadStudents(),
            color: ThemeController.primaryPurple,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileHeader(student, isDark),
                  const SizedBox(height: 32),
                  PremiumSectionTitle(
                    title: 'Academic Progress',
                    isDark: isDark,
                  ),
                  _buildAcademicOverview(student, isDark),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      PremiumSectionTitle(
                        title: 'Subjects & Assessments',
                        isDark: isDark,
                      ),
                      TextButton.icon(
                        onPressed: () => _showAddSubjectDialog(context),
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          size: 20,
                          color: ThemeController.primaryPurple,
                        ),
                        label: Text(
                          'Add Subject',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.bold,
                            color: ThemeController.primaryPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildSubjectsList(student, isDark),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(Student student, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ThemeController.primaryPurple, ThemeController.primaryBlue],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: ThemeController.primaryPurple.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: const Color(0xFFF1F5F9),
                  backgroundImage: student.profileImage.isNotEmpty
                      ? FileImage(File(student.profileImage))
                      : null,
                  child: student.profileImage.isEmpty
                      ? Text(
                          student.name.isNotEmpty
                              ? student.name[0].toUpperCase()
                              : '?',
                          style: GoogleFonts.outfit(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: ThemeController.primaryPurple,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Roll No: ${student.rollNumber}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        student.category,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildHeaderInfoItem(
                Icons.class_rounded,
                student.className,
                'Current Class',
              ),
              Container(width: 1, height: 30, color: Colors.white24),
              _buildHeaderInfoItem(
                Icons.email_rounded,
                student.email,
                'Contact Email',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInfoItem(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: Colors.white70),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 10, color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _buildAcademicOverview(Student student, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: PremiumStatCard(
            label: 'Current CGPA',
            value: Text(
              student.cgpa.toStringAsFixed(2),
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: ThemeController.successGreen,
              ),
            ),
            icon: Icons.auto_graph_rounded,
            color: ThemeController.successGreen,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: PremiumStatCard(
            label: 'Assessments',
            value: Text(
              student.subjects
                  .fold(0, (sum, sub) => sum + sub.grades.length)
                  .toString(),
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: ThemeController.primaryBlue,
              ),
            ),
            icon: Icons.checklist_rtl_rounded,
            color: ThemeController.primaryBlue,
            isDark: isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectsList(Student student, bool isDark) {
    if (student.subjects.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Text(
            'No subjects added yet',
            style: GoogleFonts.inter(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: student.subjects.length,
      itemBuilder: (context, index) {
        final subject = student.subjects[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black12
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 4,
            ),
            shape: const RoundedRectangleBorder(side: BorderSide.none),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: ThemeController.primaryPurple.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.book_rounded,
                color: ThemeController.primaryPurple,
                size: 20,
              ),
            ),
            title: Text(
              subject.name,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Text(
              '${subject.grades.length} recorded assessments',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
            ),
            trailing: _buildSubjectAverage(subject),
            children: [
              const Divider(height: 1),
              _buildGradesList(student.id, subject, isDark),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(
                    Routes.gradeEntry,
                    arguments: {
                      'studentId': student.id,
                      'subjectId': subject.id,
                    },
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New Assessment'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeController.primaryPurple.withValues(
                      alpha: 0.1,
                    ),
                    foregroundColor: ThemeController.primaryPurple,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubjectAverage(Subject subject) {
    if (subject.grades.isEmpty) return const SizedBox();
    final avg =
        subject.grades.fold(0.0, (sum, g) => sum + g.marks) /
        subject.grades.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ThemeController.successGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        avg.toStringAsFixed(1),
        style: GoogleFonts.outfit(
          fontWeight: FontWeight.bold,
          color: ThemeController.successGreen,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildGradesList(String studentId, Subject subject, bool isDark) {
    if (subject.grades.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'No assessments yet',
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: subject.grades.length,
      itemBuilder: (context, index) {
        final grade = subject.grades[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 4,
          ),
          title: Text(
            grade.assessmentName,
            style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: Text(
            grade.gradeType,
            style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                grade.marks.toString(),
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: ThemeController.primaryPurple,
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  size: 18,
                  color: Colors.grey,
                ),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(Icons.edit_rounded, size: 16),
                        const SizedBox(width: 8),
                        const Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.delete_rounded,
                          size: 16,
                          color: ThemeController.errorRed,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Delete',
                          style: TextStyle(color: ThemeController.errorRed),
                        ),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'edit') {
                    _editGrade(studentId, subject, index, grade);
                  } else if (value == 'delete') {
                    _deleteGrade(studentId, subject.id, index);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddSubjectDialog(BuildContext context) {
    String subjectName = '';
    String subjectCode = '';
    Get.dialog(
      AlertDialog(
        backgroundColor: Get.isDarkMode
            ? const Color(0xFF1E293B)
            : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Add New Subject',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onChanged: (v) => subjectName = v,
              decoration: const InputDecoration(hintText: 'Subject Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => subjectCode = v,
              decoration: const InputDecoration(hintText: 'Subject Code'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (subjectName.isNotEmpty) {
                final student = controller.getStudentById(studentId);
                if (student != null) {
                  final newSubject = Subject(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: subjectName,
                    code: subjectCode,
                    credits: 3.0,
                    instructor: 'Not Assigned',
                    grades: [],
                  );
                  controller.updateStudent(
                    student.copyWith(
                      subjects: [...student.subjects, newSubject],
                    ),
                  );
                }
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ThemeController.primaryPurple,
            ),
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _editGrade(String studentId, Subject subject, int index, Grade grade) {
    Get.toNamed(
      Routes.gradeEntry,
      arguments: {
        'studentId': studentId,
        'subjectId': subject.id,
        'gradeIndex': index,
        'grade': grade,
      },
    );
  }

  void _deleteGrade(String studentId, String subjectId, int index) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Get.isDarkMode
            ? const Color(0xFF1E293B)
            : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Delete Assessment',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: const Text('Are you sure you want to remove this record?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              controller.deleteGrade(studentId, subjectId, index);
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ThemeController.errorRed,
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
