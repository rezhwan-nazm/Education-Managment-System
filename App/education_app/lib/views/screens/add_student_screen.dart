import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/student_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../models/student.dart';
import '../widgets/premium_components.dart';
import 'dart:io';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final controller = Get.find<StudentController>();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _rollController;
  late TextEditingController _classController;
  String? _selectedCategory;
  String _profileImage = '';
  Student? _editingStudent;

  @override
  void initState() {
    super.initState();
    _editingStudent = Get.arguments as Student?;
    _nameController = TextEditingController(text: _editingStudent?.name ?? '');
    _emailController = TextEditingController(
      text: _editingStudent?.email ?? '',
    );
    _phoneController = TextEditingController(
      text: _editingStudent?.phone ?? '',
    );
    _rollController = TextEditingController(
      text: _editingStudent?.rollNumber ?? '',
    );
    _classController = TextEditingController(
      text: _editingStudent?.className ?? '',
    );
    _selectedCategory = _editingStudent?.category ?? 'IT';
    _profileImage = _editingStudent?.profileImage ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PremiumScaffold(
      appBar: PremiumAppBar(
        title: _editingStudent == null ? 'Add Student' : 'Edit Profile',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildImagePicker(isDark),
              const SizedBox(height: 32),
              _buildInputField(
                label: 'Full Name',
                controller: _nameController,
                icon: Icons.person_outline_rounded,
                isDark: isDark,
              ),
              const SizedBox(height: 20),
              _buildInputField(
                label: 'Email Address',
                controller: _emailController,
                icon: Icons.email_outlined,
                isDark: isDark,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              _buildInputField(
                label: 'Phone Number',
                controller: _phoneController,
                icon: Icons.phone_outlined,
                isDark: isDark,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildInputField(
                      label: 'Roll Number',
                      controller: _rollController,
                      icon: Icons.badge_outlined,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildInputField(
                      label: 'Class',
                      controller: _classController,
                      icon: Icons.class_outlined,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildCategorySelector(isDark),
              const SizedBox(height: 48),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker(bool isDark) {
    return Center(
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  ThemeController.primaryPurple,
                  ThemeController.primaryBlue,
                ],
              ),
            ),
            child: CircleAvatar(
              radius: 60,
              backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              backgroundImage: _profileImage.isNotEmpty
                  ? FileImage(File(_profileImage))
                  : null,
              child: _profileImage.isEmpty
                  ? Icon(
                      Icons.person_rounded,
                      size: 60,
                      color: ThemeController.primaryPurple.withValues(
                        alpha: 0.5,
                      ),
                    )
                  : null,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ThemeController.primaryPurple,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? const Color(0xFF0F172A) : Colors.white,
                    width: 3,
                  ),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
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
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: (v) => v!.isEmpty ? 'Required field' : null,
        ),
      ],
    );
  }

  Widget _buildCategorySelector(bool isDark) {
    final categories = controller
        .getCategories()
        .where((c) => c != 'All')
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Department / Category',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: categories.map((cat) {
            final isSelected = _selectedCategory == cat;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  labelStyle: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white60 : Colors.black54),
                  ),
                  backgroundColor: isDark
                      ? const Color(0xFF1E293B)
                      : Colors.white,
                  selectedColor: ThemeController.primaryPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (v) => setState(() => _selectedCategory = cat),
                ),
              ),
            );
          }).toList(),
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
          _editingStudent == null ? 'Create Student Record' : 'Save Changes',
          style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => _profileImage = image.path);
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final student = Student(
        id:
            _editingStudent?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        rollNumber: _rollController.text,
        className: _classController.text,
        category: _selectedCategory ?? 'IT',
        profileImage: _profileImage,
        subjects: _editingStudent?.subjects ?? [],
        dateOfAdmission: _editingStudent?.dateOfAdmission ?? DateTime.now(),
      );
      if (_editingStudent == null) {
        controller.addStudent(student);
      } else {
        controller.updateStudent(student);
      }
      Get.back();
    }
  }
}
