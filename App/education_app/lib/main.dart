import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'routes/app_routes.dart';
import 'controllers/student_controller.dart';
import 'controllers/theme_controller.dart';
import 'controllers/attendance_controller.dart';
import 'controllers/feedback_controller.dart';
import 'controllers/auth_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await GetStorage.init('EducationAppStorage');
  } catch (e) {
    debugPrint('GetStorage init failed: $e');
  }

  // Initialize controllers
  Get.put(AuthController());
  Get.put(StudentController());
  Get.put(AttendanceController());
  Get.put(FeedbackController());
  Get.put(ThemeController());

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return GetMaterialApp(
      title: 'Education Manager',
      theme: themeController.lightTheme,
      darkTheme: themeController.darkTheme,
      themeMode: ThemeMode.system, // ThemeController will override this onReady
      initialRoute: Routes.splash,
      getPages: AppPages.pages,
      debugShowCheckedModeBanner: false,
    );
  }
}
