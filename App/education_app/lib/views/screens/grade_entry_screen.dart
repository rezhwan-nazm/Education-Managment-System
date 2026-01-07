import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../models/student.dart';
import '../widgets/premium_components.dart';

class GradeEntryScreen extends StatefulWidget {
  const GradeEntryScreen({super.key});

  @override
  State<GradeEntryScreen> createState() => _GradeEntryScreenState();
}

class _GradeEntryScreenState extends State<GradeEntryScreen> {
  final controller = Get.find<StudentController>();
  final _formKey = GlobalKey<FormState>();

  late String studentId;
  late String subjectId;
  int? gradeIndex;
  Grade? editingGrade;

  late TextEditingController _nameController;
  late TextEditingController _scoreController;
  late TextEditingController _totalController;
  String? _selectedType = 'Midterm';

  final List<String> _gradeTypes = [
    'Quiz',
    'Midterm',
    'Final',
    'Assignment',
    'Project',
  ];

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    studentId = args['studentId'];
    subjectId = args['subjectId'];
    gradeIndex = args['gradeIndex'];
    editingGrade = args['grade'];

    _nameController = TextEditingController(
      text: editingGrade?.assessmentName ?? '',
    );
    _scoreController = TextEditingController(
      text: editingGrade?.marks.toString() ?? '',
    );
    _totalController = TextEditingController(
      text: editingGrade?.totalMarks.toString() ?? '100',
    );
    _selectedType = editingGrade?.gradeType ?? 'Midterm';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PremiumScaffold(
      appBar: PremiumAppBar(
        title: editingGrade == null ? 'New Assessment' : 'Update Record',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PremiumHeaderCard(
                title: 'Academic Entry',
                subtitle: 'Record assessment performance',
                icon: Icons.history_edu_rounded,
              ),
              const SizedBox(height: 32),
              _buildInputField(
                label: 'Assessment Title',
                controller: _nameController,
                icon: Icons.title_rounded,
                hint: 'e.g. Unit Test 1',
                isDark: isDark,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildInputField(
                      label: 'Score',
                      controller: _scoreController,
                      icon: Icons.numbers_rounded,
                      hint: '85',
                      isDark: isDark,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildInputField(
                      label: 'Total',
                      controller: _totalController,
                      icon: Icons.analytics_outlined,
                      hint: '100',
                      isDark: isDark,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildTypeSelector(isDark),
              const SizedBox(height: 48),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required bool isDark,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.inter(fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              size: 20,
              color: ThemeController.primaryPurple,
            ),
            filled: true,
            fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: isDark ? Colors.white10 : Colors.black12,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: isDark ? Colors.white10 : Colors.black12,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: ThemeController.primaryPurple,
                width: 2,
              ),
            ),
          ),
          validator: (v) => v!.isEmpty ? 'Required' : null,
        ),
      ],
    );
  }

  Widget _buildTypeSelector(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedType,
              isExpanded: true,
              dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              items: _gradeTypes
                  .map(
                    (t) => DropdownMenuItem(
                      value: t,
                      child: Text(t, style: GoogleFonts.inter(fontSize: 14)),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedType = v),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: ThemeController.primaryPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
        ),
        child: Text(
          editingGrade == null ? 'Confirm Record' : 'Apply Changes',
          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final grade = Grade(
        assessmentName: _nameController.text,
        marks: double.parse(_scoreController.text),
        totalMarks: double.parse(_totalController.text),
        gradeType: _selectedType ?? 'Other',
      );
      if (editingGrade == null) {
        controller.addGrade(studentId, subjectId, grade);
      } else if (gradeIndex != null) {
        controller.updateGrade(studentId, subjectId, gradeIndex!, grade);
      }
      Get.back();
    }
  }
}
