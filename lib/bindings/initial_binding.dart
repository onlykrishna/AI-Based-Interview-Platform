import 'package:get/get.dart';
import '../services/firebase/firebase_service.dart';
import '../services/firebase/auth_service.dart';
import '../services/firebase/firestore_service.dart';
import '../services/firebase/storage_service.dart';
import '../services/socket_service.dart';
import '../controllers/auth_controller.dart';
import '../controllers/interview_controller.dart';
import '../controllers/audio_controller.dart';
import '../controllers/resume_controller.dart';
import '../controllers/home_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Put core services
    Get.put<AuthService>(AuthService(), permanent: true);
    Get.put<FirestoreService>(FirestoreService(), permanent: true);
    Get.put<StorageService>(StorageService(), permanent: true);
    
    // Ensure SocketService is available (already put in main.dart)
    // We can re-put it here to be explicit about dependencies
    if (!Get.isRegistered<SocketService>()) {
      Get.lazyPut<SocketService>(() => SocketService(), fenix: true);
    }

    // Put controllers with bindings
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<InterviewController>(() => InterviewController(), fenix: true);
    Get.lazyPut<AudioController>(() => AudioController(), fenix: true);
    Get.lazyPut<ResumeController>(() => ResumeController(), fenix: true);
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
  }
}
