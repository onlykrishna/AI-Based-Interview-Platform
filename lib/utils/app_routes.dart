import 'package:get/get.dart';
import '../pages/splash/splash_screen.dart';
import '../pages/auth/login_screen.dart';
import '../pages/auth/signup_screen.dart';
import '../pages/home/home_screen.dart';
import '../pages/resume/resume_upload_screen.dart';
import '../pages/interview/interview_setup_screen.dart';
import '../pages/interview/interview_question_screen.dart';
import '../pages/report/report_screen.dart';
import '../bindings/auth_binding.dart';

import '../pages/profile/profile_complete_screen.dart';

import '../pages/admin/admin_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String resumeUpload = '/resume-upload';
  static const String interviewSetup = '/interview-setup';

  static const String interviewQuestion = '/interview-question';
  static const String report = '/report';
  static const String profileComplete = '/profile-complete';
  static const String admin = '/admin';
  static const String jobDetails = '/job-details';

  static final routes = [
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(
      name: login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: signup,
      page: () => const SignupScreen(),
      binding: AuthBinding(),
    ),
    GetPage(name: home, page: () => HomeScreen()),
    GetPage(name: resumeUpload, page: () => const ResumeUploadScreen()),
    GetPage(name: interviewSetup, page: () => const InterviewSetupScreen()),
    GetPage(name: interviewQuestion, page: () => const InterviewQuestionScreen()),
    GetPage(name: report, page: () => const ReportScreen()),
    GetPage(name: profileComplete, page: () => const ProfileCompleteScreen()),
    GetPage(name: admin, page: () => const AdminScreen()),
  ];
}

