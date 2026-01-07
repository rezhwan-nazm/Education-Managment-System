import 'package:get/get.dart';
import '../views/screens/splash_screen.dart';
import '../views/screens/home_screen.dart';
import '../views/screens/add_student_screen.dart';
import '../views/screens/student_details_screen.dart';
import '../views/screens/login_screen.dart';
import '../views/screens/grade_entry_screen.dart';
import '../views/screens/attendance_report_screen.dart';
import '../views/screens/attendance_screen.dart';
import '../views/screens/statistics_screen.dart';

abstract class Routes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String home = '/home';
  static const String addStudent = '/add-student';
  static const String studentDetails = '/student-details';
  static const String statistics = '/statistics';
  static const String attendance = '/attendance';
  static const String gradeEntry = '/grade-entry';
  static const String attendanceReport = '/attendance-report';
}

abstract class AppPages {
  static final pages = [
    GetPage(
      name: Routes.splash,
      page: () => SplashScreen(),
      transition: Transition.fade,
    ),
    GetPage(
      name: Routes.login,
      page: () => LoginScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.home,
      page: () => HomeScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.addStudent,
      page: () => AddStudentScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.studentDetails,
      page: () => StudentDetailsScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.statistics,
      page: () => StatisticsScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.attendance,
      page: () => AttendanceScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.gradeEntry,
      page: () => GradeEntryScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.attendanceReport,
      page: () => AttendanceReportScreen(),
      transition: Transition.rightToLeft,
    ),
  ];
}
