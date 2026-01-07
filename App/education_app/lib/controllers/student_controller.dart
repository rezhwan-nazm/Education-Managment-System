import 'package:get/get.dart';
import '../models/student.dart';
import '../services/api_service.dart';
import '../views/widgets/custom_snackbar.dart';

class StudentController extends GetxController {
  final students = <Student>[].obs;
  final filteredStudents = <Student>[].obs;
  final searchQuery = ''.obs;
  final selectedCategory = 'All'.obs;

  final ApiService _apiService = ApiService();
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadStudents();
    debounce(
      searchQuery,
      (_) => filterStudents(),
      time: Duration(milliseconds: 500),
    );
  }

  Future<void> loadStudents() async {
    isLoading.value = true;
    try {
      final fetchedStudents = await _apiService.getStudents();
      students.value = fetchedStudents;
      filterStudents();
    } catch (e) {
      CustomSnackbar.showError(
        title: 'Connection Error',
        message: 'Unable to fetch student data: $e',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addStudent(Student student) async {
    try {
      await _apiService.addStudent(student);
      students.add(student);
      filterStudents();
      CustomSnackbar.showSuccess(
        title: 'Student Added',
        message: 'New student profile created successfully',
      );
      loadStudents(); // Reload to get potential server-generated IDs if needed
    } catch (e) {
      CustomSnackbar.showError(
        title: 'Add Failed',
        message: 'Could not create student profile: $e',
      );
    }
  }

  Future<void> updateStudent(Student student) async {
    try {
      await _apiService.updateStudent(student);
      final index = students.indexWhere((s) => s.id == student.id);
      if (index != -1) {
        students[index] = student;
        filterStudents();
        CustomSnackbar.showSuccess(
          title: 'Profile Updated',
          message: 'Student information saved successfully',
        );
      }
    } catch (e) {
      CustomSnackbar.showError(
        title: 'Update Failed',
        message: 'Could not save student changes: $e',
      );
    }
  }

  Future<void> deleteStudent(String id) async {
    try {
      await _apiService.deleteStudent(id);
      students.removeWhere((s) => s.id == id);
      filterStudents();
      CustomSnackbar.showSuccess(
        title: 'Student Deleted',
        message: 'Student record removed permanently',
      );
    } catch (e) {
      CustomSnackbar.showError(
        title: 'Delete Failed',
        message: 'Could not remove student record: $e',
      );
    }
  }

  Future<void> addGrade(String studentId, String subjectId, Grade grade) async {
    final student = getStudentById(studentId);
    if (student == null) return;

    final subjectIndex = student.subjects.indexWhere((s) => s.id == subjectId);
    if (subjectIndex == -1) return;

    final subject = student.subjects[subjectIndex];
    final updatedSubject = subject.copyWith(grades: [...subject.grades, grade]);

    final subjects = [...student.subjects];
    subjects[subjectIndex] = updatedSubject;

    final updatedStudent = student.copyWith(subjects: subjects);
    await updateStudent(updatedStudent);
  }

  Future<void> updateGrade(
    String studentId,
    String subjectId,
    int gradeIndex,
    Grade updatedGrade,
  ) async {
    final student = getStudentById(studentId);
    if (student == null) return;

    final subjectIndex = student.subjects.indexWhere((s) => s.id == subjectId);
    if (subjectIndex == -1) return;

    final subject = student.subjects[subjectIndex];
    if (gradeIndex < 0 || gradeIndex >= subject.grades.length) return;

    final updatedGrades = [...subject.grades];
    updatedGrades[gradeIndex] = updatedGrade;

    final updatedSubject = subject.copyWith(grades: updatedGrades);

    final subjects = [...student.subjects];
    subjects[subjectIndex] = updatedSubject;

    final updatedStudent = student.copyWith(subjects: subjects);
    await updateStudent(updatedStudent);
  }

  Future<void> deleteGrade(
    String studentId,
    String subjectId,
    int gradeIndex,
  ) async {
    final student = getStudentById(studentId);
    if (student == null) return;

    final subjectIndex = student.subjects.indexWhere((s) => s.id == subjectId);
    if (subjectIndex == -1) return;

    final subject = student.subjects[subjectIndex];
    if (gradeIndex < 0 || gradeIndex >= subject.grades.length) return;

    final updatedGrades = [...subject.grades];
    updatedGrades.removeAt(gradeIndex);

    final updatedSubject = subject.copyWith(grades: updatedGrades);

    final subjects = [...student.subjects];
    subjects[subjectIndex] = updatedSubject;

    final updatedStudent = student.copyWith(subjects: subjects);
    await updateStudent(updatedStudent);
  }

  void filterStudents() {
    List<Student> filtered = students;

    // Filter by category
    if (selectedCategory.value != 'All') {
      filtered = filtered
          .where((s) => s.category == selectedCategory.value)
          .toList();
    }

    // Filter by search query
    if (searchQuery.value.isNotEmpty) {
      filtered = filtered.where((s) {
        final query = searchQuery.value.toLowerCase();
        return s.name.toLowerCase().contains(query) ||
            s.email.toLowerCase().contains(query) ||
            s.rollNumber.toLowerCase().contains(query) ||
            s.className.toLowerCase().contains(query);
      }).toList();
    }

    filteredStudents.value = filtered;
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  void updateSelectedCategory(String category) {
    selectedCategory.value = category;
    filterStudents();
  }

  Student? getStudentById(String id) {
    try {
      return students.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  List<String> getCategories() {
    return ['All', 'IT', 'Database', 'Network'];
  }

  double getAverageGPA() {
    if (students.isEmpty) return 0.0;
    double total = students.fold(0.0, (sum, student) => sum + student.cgpa);
    return total / students.length;
  }

  int getTotalStudents() => students.length;

  List<Student> getTopStudents({int limit = 5}) {
    final sorted = [...students];
    sorted.sort((a, b) => b.cgpa.compareTo(a.cgpa));
    return sorted.take(limit).toList();
  }
}
