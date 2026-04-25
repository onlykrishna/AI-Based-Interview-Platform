import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/firebase/firebase_service.dart';
import 'bindings/initial_binding.dart';
import 'utils/app_routes.dart';
import 'services/socket_service.dart';
import 'theme/app_colors.dart';

import 'package:firebase_app_check/firebase_app_check.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load .env first
  try {
    await dotenv.load(fileName: ".env");
    print('✓ .env loaded successfully');
  } catch (e) {
    print('✗ .env load failed: $e. Using fallbacks.');
  }

  // 2. Initialize Firebase
  try {
    await FirebaseService.initialize();
    
    print('✓ Firebase Project: ${Firebase.app().options.projectId}');
    
    // 3. Initialize App Check
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.debug,
      appleProvider: AppleProvider.deviceCheck,
    );
    print('✓ Firebase & App Check initialized');
  } catch (e) {
    print('✗ Firebase Initialization error: $e');
  }

  // 4. Initialize Socket Service (depends on .env)
  try {
    await Get.putAsync(() => SocketService().init());
    print('✓ SocketService initialized');
  } catch (e) {
    print('✗ SocketService initialization error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'AI Interview Platform',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: AppColors.primaryBlue,
        scaffoldBackgroundColor: AppColors.spaceBlue,
        colorScheme: ColorScheme.dark(
          primary: AppColors.primaryBlue,
          secondary: AppColors.neonCyan,
          surface: AppColors.deepBlue,
          background: AppColors.spaceBlue,
        ),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.routes,
      initialBinding: InitialBinding(),
      debugShowCheckedModeBanner: false,
    );
  }
}
