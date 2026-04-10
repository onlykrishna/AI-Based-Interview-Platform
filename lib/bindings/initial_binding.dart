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

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Put core services
    Get.put<AuthService>(AuthService(), permanent: true);

    Get.put<FirestoreService>(FirestoreService(), permanent: true);

    Get.put<StorageService>(StorageService(), permanent: true);

    Get.putAsync<SocketService>(() => SocketService().init(), permanent: true);

    // Put controllers with bindings
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);

    Get.lazyPut<InterviewController>(() => InterviewController(), fenix: true);

    Get.lazyPut<AudioController>(() => AudioController(), fenix: true);

    Get.lazyPut<ResumeController>(() => ResumeController(), fenix: true);
  }
}
