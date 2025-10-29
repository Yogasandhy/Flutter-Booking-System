import 'package:get/get.dart';

import '../presentation/pages/login_page.dart';
import '../presentation/pages/dashboard_page.dart';
import '../presentation/pages/tutor_list_page.dart';
import '../presentation/pages/tutor_detail_page.dart';
import '../presentation/pages/my_bookings_page.dart';
import '../presentation/pages/tutor_dashboard_page.dart';
import '../presentation/pages/availability_page.dart';
import '../presentation/pages/tutor_sessions_page.dart';
import '../presentation/pages/register_page.dart';
import '../presentation/pages/profile_page.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard'; // parent
  static const String tutors = '/tutors';
  static const String tutorDetail = '/tutors/:id';
  static const String bookings = '/bookings';
  static const String profile = '/profile';

  static const String tutorDashboard = '/tutor-dashboard';
  static const String availability = '/availability';
  static const String tutorSessions = '/tutor-sessions';

  static List<GetPage<dynamic>> pages = [
    GetPage(name: login, page: () => const LoginPage()),
    GetPage(name: register, page: () => const RegisterPage()),
    GetPage(name: dashboard, page: () => const DashboardPage()),
    GetPage(name: tutors, page: () => const TutorListPage()),
    GetPage(name: tutorDetail, page: () => const TutorDetailPage()),
    GetPage(name: bookings, page: () => const MyBookingsPage()),
  GetPage(name: profile, page: () => const ProfilePage()),
    GetPage(name: tutorDashboard, page: () => const TutorDashboardPage()),
    GetPage(name: availability, page: () => const AvailabilityPage()),
    GetPage(name: tutorSessions, page: () => const TutorSessionsPage()),
  ];
}
