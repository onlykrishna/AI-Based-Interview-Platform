import 'dart:io';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import '../services/firebase/storage_service.dart';
import '../services/firebase/firestore_service.dart';
import '../services/firebase/firebase_service.dart';

class ResumeController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  // Observables
  final RxBool isLoading = false.obs;
  final Rx<PlatformFile?> selectedResume = Rx<PlatformFile?>(null);
  final RxString errorMessage = ''.obs;
  final RxString resumeId = ''.obs;

  Future<void> pickResume() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        // Validate file size (5MB max)
        if (file.size > 5 * 1024 * 1024) {
          errorMessage.value = 'File size must be less than 5MB';
          return;
        }

        selectedResume.value = file;
        errorMessage.value = '';
      }
    } catch (e) {
      errorMessage.value = 'Error picking file: $e';
    }
  }

  void clearResume() {
    selectedResume.value = null;
    errorMessage.value = '';
  }

  Future<void> uploadAndProceed() async {
    try {
      if (selectedResume.value == null) {
        errorMessage.value = 'Please select a resume';
        return;
      }

      isLoading.value = true;
      errorMessage.value = '';

      final file = selectedResume.value!;
      final userId = FirebaseService.currentUserId;

      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Upload to Firebase Storage
      final String filePath = file.path!;
      final fileUrl = await _storageService.uploadResume(
        File(filePath),
        userId,
      );

      // Save metadata to Firestore
      final docRef = await _firestoreService.saveResume(userId, {
        'fileName': file.name,
        'fileUrl': fileUrl,
        'fileSize': file.size,
        'mimeType': file.extension,
      });

      resumeId.value = docRef;

      // Navigate to next step
      Get.toNamed('/resume-preview', arguments: {'resumeId': docRef});
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
