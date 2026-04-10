import 'package:get/get.dart';
import '../pages/splash/splash_screen.dart';
import '../pages/auth/login_screen.dart';
import '../pages/auth/signup_screen.dart';
import '../pages/home/home_screen.dart';
import '../pages/resume/resume_upload_screen.dart';
import '../pages/resume/resume_preview_screen.dart';
import '../bindings/auth_binding.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String resumeUpload = '/resume-upload';
  static const String resumePreview = '/resume-preview';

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
    GetPage(name: home, page: () => const HomeScreen()),
    GetPage(name: resumeUpload, page: () => const ResumeUploadScreen()),
    GetPage(name: resumePreview, page: () => const ResumePreviewScreen()),
  ];
}
