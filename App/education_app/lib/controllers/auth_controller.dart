import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../controllers/student_controller.dart';
import '../views/widgets/custom_snackbar.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final RxBool isLoggedIn = false.obs;
  final RxString currentUser = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    // Initialize default users
    await _authService.initializeDefaultUsers();

    // Check if already logged in
    final loggedIn = await _authService.isLoggedIn();
    if (loggedIn) {
      isLoggedIn.value = true;
      currentUser.value = await _authService.getCurrentUser() ?? '';
    }
  }

  Future<bool> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      errorMessage.value = 'Please enter username and password';
      return false;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final user = await _authService.login(username, password);

      if (user != null) {
        isLoggedIn.value = true;
        currentUser.value = username;
        isLoading.value = false;
        return true;
      } else {
        errorMessage.value = 'Invalid username or password';
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Login failed: $e';
      isLoading.value = false;
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    isLoggedIn.value = false;
    currentUser.value = '';
  }

  Future<void> refreshData() async {
    isLoading.value = true;

    try {
      // Refresh student data
      final studentController = Get.find<StudentController>();
      studentController.loadStudents();

      CustomSnackbar.showInfo(
        title: 'Refreshed',
        message: 'Data has been refreshed successfully',
      );
    } catch (e) {
      CustomSnackbar.showError(
        title: 'Error',
        message: 'Failed to refresh data',
      );
    } finally {
      isLoading.value = false;
    }
  }
}
