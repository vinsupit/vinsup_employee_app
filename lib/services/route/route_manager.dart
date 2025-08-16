import 'package:get/get.dart';
import 'package:vinsup_infotech/screens/authentication/register.dart';
import 'package:vinsup_infotech/screens/dashboard/ui/dashboard.dart';
import 'package:vinsup_infotech/screens/employees/employee_attendance.dart';
import 'package:vinsup_infotech/screens/profile/profile.dart';
import 'package:vinsup_infotech/screens/salary_report/salary_report.dart';
import 'package:vinsup_infotech/screens/students/attendance_details.dart';
import 'package:vinsup_infotech/screens/students/attendance/attendance_list.dart';
import 'package:vinsup_infotech/services/route/route.dart';
import '../../screens/authentication/login.dart';
import '../../screens/splashscreen/splash_screen.dart';
import '../../screens/students/attendance/student_attendence.dart';

class VinsupRouteManager {
  static final routes = [
    GetPage(
      name: VinsupRoutes.splashscreen,
      page: () => SplashScreen(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: VinsupRoutes.login,
      page: () => LoginScreen(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: VinsupRoutes.register,
      page: () => Register(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: VinsupRoutes.dashboard,
      page: () => Dashboard(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: VinsupRoutes.profile,
      page: () => ProfileScreen(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: VinsupRoutes.empattendance,
      page: () => EmployeeAttendance(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: VinsupRoutes.studattendance,
      page: () => StudentAttendance(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: VinsupRoutes.attendancelist,
      page: () => AttendanceList(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: VinsupRoutes.attendancedetails,
      page: () => AttendanceDetails(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: VinsupRoutes.salaryreport,
      page: () => SalaryReport(),
      transition: Transition.noTransition,
    ),
  ];
}
