import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../controllers/attendance_controller.dart';
import '../../controllers/student_controller.dart';
import '../../controllers/theme_controller.dart';
import '../widgets/premium_components.dart';

class AttendanceReportScreen extends StatefulWidget {
  const AttendanceReportScreen({super.key});

  @override
  State<AttendanceReportScreen> createState() => _AttendanceReportScreenState();
}

class _AttendanceReportScreenState extends State<AttendanceReportScreen> {
  final attendanceController = Get.find<AttendanceController>();
  final studentController = Get.find<StudentController>();
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PremiumScaffold(
      appBar: const PremiumAppBar(title: 'Attendance Report'),
      body: Obx(() {
        final students = studentController.students;
        return Column(
          children: [
            _buildDateSelector(isDark),
            _buildSummaryHeader(isDark, students),
            Expanded(child: _buildReportList(isDark, students)),
          ],
        );
      }),
    );
  }

  Widget _buildDateSelector(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: InkWell(
        onTap: () => _selectDate(context),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ThemeController.primaryPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.calendar_today_rounded,
                  color: ThemeController.primaryPurple,
                  size: 22,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Report Date',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('EEEE, MMM dd, yyyy').format(selectedDate),
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white12 : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.edit_calendar_rounded,
                  color: ThemeController.primaryPurple,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Get.isDarkMode
            ? ThemeData.dark().copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: ThemeController.primaryPurple,
                  surface: Color(0xFF1E293B),
                ),
              )
            : ThemeData.light().copyWith(
                colorScheme: const ColorScheme.light(
                  primary: ThemeController.primaryPurple,
                ),
              ),
        child: child!,
      ),
    );
    if (picked != null && picked != selectedDate) {
      setState(() => selectedDate = picked);
    }
  }

  Widget _buildSummaryHeader(bool isDark, List<dynamic> students) {
    int totalStudents = students.length;
    int presentToday = 0;
    int absentToday = 0;

    for (var student in students) {
      final stats = attendanceController.getStudentAttendance(student.id);
      final todayRecord = stats.records.firstWhereOrNull(
        (r) => attendanceController.isSameDay(r.date, selectedDate),
      );
      if (todayRecord != null) {
        if (todayRecord.isPresent) {
          presentToday++;
        } else {
          absentToday++;
        }
      }
    }

    int totalMarked = presentToday + absentToday;
    double percentage = totalMarked > 0
        ? (presentToday / totalMarked) * 100
        : 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: PremiumHeaderCard(
        title: 'Daily Summary',
        subtitle: DateFormat('MMM dd, yyyy').format(selectedDate),
        icon: Icons.bar_chart_rounded,
        actionWidgets: [
          _buildSummaryStat('Present', presentToday.toString()),
          _buildSummaryStat('Absent', absentToday.toString()),
          _buildSummaryStat('Rate', '${percentage.toStringAsFixed(0)}%'),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildReportList(bool isDark, List<dynamic> students) {
    if (students.isEmpty) {
      return Center(
        child: Text(
          'No student data available',
          style: GoogleFonts.inter(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      itemCount: students.length,
      itemBuilder: (context, index) {
        final student = students[index];
        final stats = attendanceController.getStudentAttendance(student.id);
        final todayRecord = stats.records.firstWhereOrNull(
          (r) => attendanceController.isSameDay(r.date, selectedDate),
        );

        // Determine status for selected date
        String statusText = 'Not Marked';
        Color statusColor = Colors.grey;
        IconData statusIcon = Icons.remove_circle_outline;

        if (todayRecord != null) {
          if (todayRecord.isPresent) {
            statusText = 'Present';
            statusColor = ThemeController.successGreen;
            statusIcon = Icons.check_circle_rounded;
          } else {
            statusText = 'Absent';
            statusColor = ThemeController.errorRed;
            statusIcon = Icons.cancel_rounded;
          }
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.2)
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              _buildAvatar(student.name, isDark),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      'Class ${student.className} • Roll ${student.rollNumber}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      statusText,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatar(String name, bool isDark) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ThemeController.primaryPurple.withValues(alpha: 0.2),
            ThemeController.primaryBlue.withValues(alpha: 0.2),
          ],
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : ThemeController.primaryPurple,
          ),
        ),
      ),
    );
  }
}
