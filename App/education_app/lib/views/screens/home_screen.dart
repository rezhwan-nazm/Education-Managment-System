import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../routes/app_routes.dart';
import '../widgets/student_card.dart';
import '../widgets/premium_components.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final StudentController controller = Get.find<StudentController>();
  final ThemeController themeController = Get.find<ThemeController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PremiumScaffold(
      appBar: PremiumAppBar(
        title: 'Education Manager',
        showBackButton: false,
        actions: [_buildThemeToggle(), _buildLogoutButton(isDark)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(Routes.addStudent),
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: Text(
          'Add Student',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: ThemeController.primaryPurple,
      ),
      body: Column(
        children: [
          _buildHeaderSection(context, isDark),
          Expanded(child: _buildStudentList(context, isDark)),
        ],
      ),
    );
  }

  Widget _buildThemeToggle() {
    return Obx(() {
      final isDark = themeController.isDarkMode.value;
      return Container(
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : ThemeController.primaryPurple.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: isDark ? Colors.amber : ThemeController.primaryPurple,
            size: 20,
          ),
          onPressed: () => themeController.toggleTheme(),
        ),
      );
    });
  }

  Widget _buildLogoutButton(bool isDark) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.1)
            : ThemeController.primaryPurple.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: const Icon(
          Icons.logout_rounded,
          color: ThemeController.errorRed,
          size: 20,
        ),
        onPressed: () => Get.offAllNamed(Routes.login),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(
        children: [
          _buildSearchBar(isDark),
          const SizedBox(height: 20),
          _buildCategoryFilters(isDark),
          const SizedBox(height: 10),
          _buildQuickActionsRow(isDark),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        onChanged: (value) => controller.updateSearchQuery(value),
        style: GoogleFonts.inter(fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Search students...',
          hintStyle: GoogleFonts.inter(color: Colors.grey),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: ThemeController.primaryPurple,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildCategoryFilters(bool isDark) {
    final categories = controller.getCategories();

    return SizedBox(
      height: 44,
      child: Obx(() {
        final selectedCat = controller.selectedCategory.value;
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = selectedCat == category;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: FilterChip(
                selected: isSelected,
                label: Text(category),
                labelStyle: GoogleFonts.inter(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white70 : Colors.black87),
                  fontSize: 13,
                ),
                backgroundColor: isDark
                    ? const Color(0xFF1E293B)
                    : Colors.white,
                selectedColor: ThemeController.primaryPurple,
                checkmarkColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected
                        ? ThemeController.primaryPurple
                        : (isDark ? Colors.white12 : Colors.black12),
                  ),
                ),
                onSelected: (_) => controller.updateSelectedCategory(category),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildQuickActionsRow(bool isDark) {
    return Row(
      children: [
        _buildActionChip(
          'Attendance',
          Icons.fact_check_rounded,
          Routes.attendance,
          ThemeController.primaryBlue,
          isDark,
        ),
        const SizedBox(width: 8),
        _buildActionChip(
          'Analytics',
          Icons.analytics_rounded,
          Routes.statistics,
          ThemeController.primaryPurple,
          isDark,
        ),
      ],
    );
  }

  Widget _buildActionChip(
    String label,
    IconData icon,
    String route,
    Color color,
    bool isDark,
  ) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Get.toNamed(route),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStudentList(BuildContext context, bool isDark) {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      final students = controller.filteredStudents.toList();

      return RefreshIndicator(
        onRefresh: () => controller.loadStudents(),
        color: ThemeController.primaryPurple,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: ThemeController.primaryPurple,
                ),
              )
            : students.isEmpty
            ? _buildEmptyState(context, isDark)
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                itemCount: students.length,
                itemBuilder: (context, index) {
                  final student = students[index];
                  return StudentCard(
                    student: student,
                    onTap: () => Get.toNamed(
                      Routes.studentDetails,
                      arguments: student.id,
                    ),
                    onEdit: () =>
                        Get.toNamed(Routes.addStudent, arguments: student),
                    onDelete: () =>
                        _showDeleteConfirmation(student.id, student.name),
                  );
                },
              ),
      );
    });
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.15),
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: ThemeController.primaryPurple.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.group_off_rounded,
                  size: 64,
                  color: ThemeController.primaryPurple.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'No students found',
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                controller.searchQuery.value.isEmpty
                    ? 'Start by adding a new student'
                    : 'Try adjusting your search filters',
                style: GoogleFonts.inter(color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(String id, String name) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Get.isDarkMode
            ? const Color(0xFF1E293B)
            : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Delete Student',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete $name? This action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              controller.deleteStudent(id);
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
