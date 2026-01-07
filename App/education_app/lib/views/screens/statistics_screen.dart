import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_controller.dart';
import '../../controllers/theme_controller.dart';
import '../widgets/premium_components.dart';

class StatisticsScreen extends StatelessWidget {
  StatisticsScreen({super.key});

  final controller = Get.find<StudentController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PremiumScaffold(
      appBar: const PremiumAppBar(title: 'Analytics'),
      body: GetX<StudentController>(
        builder: (ctrl) {
          final students = ctrl.students;
          final isLoading = ctrl.isLoading.value;

          return RefreshIndicator(
            onRefresh: () => controller.loadStudents(),
            color: ThemeController.primaryPurple,
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: ThemeController.primaryPurple,
                    ),
                  )
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMainOverviewCard(isDark),
                        const SizedBox(height: 32),
                        PremiumSectionTitle(
                          title: 'Key Academic Metrics',
                          isDark: isDark,
                        ),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.1,
                          children: [
                            PremiumStatCard(
                              label: 'Total Students',
                              value: Text(
                                students.length.toString(),
                                style: GoogleFonts.outfit(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: ThemeController.primaryPurple,
                                ),
                              ),
                              icon: Icons.people_rounded,
                              color: ThemeController.primaryPurple,
                              isDark: isDark,
                            ),
                            PremiumStatCard(
                              label: 'Average CGPA',
                              value: Text(
                                controller.getAverageGPA().toStringAsFixed(2),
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
                            PremiumStatCard(
                              label: 'Top Performers',
                              value: Text(
                                students
                                    .where((s) => s.cgpa >= 3.5)
                                    .length
                                    .toString(),
                                style: GoogleFonts.outfit(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: ThemeController.warningOrange,
                                ),
                              ),
                              icon: Icons.emoji_events_rounded,
                              color: ThemeController.warningOrange,
                              isDark: isDark,
                            ),
                            PremiumStatCard(
                              label: 'Success Rate',
                              value: Text(
                                '${_calculateSuccessRate()}%',
                                style: GoogleFonts.outfit(
                                  fontSize: 27,
                                  fontWeight: FontWeight.bold,
                                  color: ThemeController.accentCyan,
                                ),
                              ),
                              icon: Icons.verified_user_rounded,
                              color: ThemeController.accentCyan,
                              isDark: isDark,
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        PremiumSectionTitle(
                          title: 'Category Performance',
                          isDark: isDark,
                        ),
                        _buildCategoryInsights(isDark),
                        const SizedBox(height: 32),
                        PremiumSectionTitle(
                          title: 'Institutional Rankings',
                          isDark: isDark,
                        ),
                        _buildTopPerformersList(isDark),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildMainOverviewCard(bool isDark) {
    final avgGpa = controller.getAverageGPA();
    return PremiumHeaderCard(
      title: 'Institutional Insights',
      subtitle: 'Comprehensive performance analytics',
      icon: Icons.analytics_rounded,
      actionWidgets: [
        _buildHeaderStat('Highest', _getTopCGPA().toStringAsFixed(2)),
        _buildHeaderStat('Lowest', _getLowestCGPA().toStringAsFixed(2)),
        _buildHeaderStat('Avg GPA', avgGpa.toStringAsFixed(2)),
      ],
    );
  }

  Widget _buildHeaderStat(String label, String value) {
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

  Widget _buildCategoryInsights(bool isDark) {
    final students = controller.students;
    if (students.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Center(child: Text('No data available')),
      );
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: controller.getCategories().where((c) => c != 'All').map((
          cat,
        ) {
          final catStudents = students.where((s) => s.category == cat).toList();
          final avg = catStudents.isEmpty
              ? 0.0
              : catStudents.fold<double>(0.0, (sum, s) => sum + s.cgpa) /
                    catStudents.length;
          final color = _getCategoryColor(cat);

          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: PremiumProgressBar(
              label: cat,
              percentage: avg / 4.0,
              color: color,
              isDark: isDark,
              trailing: '${avg.toStringAsFixed(2)} GPA',
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTopPerformersList(bool isDark) {
    final topStudents = controller.getTopStudents(limit: 5);
    if (topStudents.isEmpty) {
      return const Center(child: Text('No student data'));
    }

    return Column(
      children: topStudents.asMap().entries.map((entry) {
        final index = entry.key + 1;
        final student = entry.value;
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
              _buildRankBadge(index),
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
                      'Roll: ${student.rollNumber} • ${student.category}',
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
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: ThemeController.successGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  student.cgpa.toStringAsFixed(2),
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    color: ThemeController.successGreen,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRankBadge(int rank) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: _getRankGradient(rank),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '#$rank',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  LinearGradient _getRankGradient(int rank) {
    if (rank == 1) {
      return const LinearGradient(
        colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
      );
    }
    if (rank == 2) {
      return const LinearGradient(
        colors: [Color(0xFFC0C0C0), Color(0xFF808080)],
      );
    }
    if (rank == 3) {
      return const LinearGradient(
        colors: [Color(0xFFCD7F32), Color(0xFF8B4513)],
      );
    }
    return const LinearGradient(
      colors: [ThemeController.primaryPurple, ThemeController.primaryBlue],
    );
  }

  Color _getCategoryColor(String cat) {
    switch (cat) {
      case 'IT':
        return ThemeController.primaryPurple;
      case 'Database':
        return ThemeController.warningOrange;
      case 'Network':
        return ThemeController.accentCyan;
      default:
        return ThemeController.primaryBlue;
    }
  }

  double _getTopCGPA() {
    if (controller.students.isEmpty) return 0.0;
    return controller.students
        .map((e) => e.cgpa)
        .reduce((a, b) => a > b ? a : b);
  }

  double _getLowestCGPA() {
    if (controller.students.isEmpty) return 0.0;
    return controller.students
        .map((e) => e.cgpa)
        .reduce((a, b) => a < b ? a : b);
  }

  int _calculateSuccessRate() {
    if (controller.students.isEmpty) return 0;
    final passing = controller.students.where((s) => s.cgpa >= 2.0).length;
    return ((passing / controller.students.length) * 100).round();
  }
}
