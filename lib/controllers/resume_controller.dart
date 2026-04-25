import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import '../services/firebase/storage_service.dart';
import '../services/firebase/firestore_service.dart';
import '../services/firebase/firebase_service.dart';
import '../utils/app_routes.dart';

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
      final resumeDocId = await _firestoreService.saveResume(userId, {
        'fileName': file.name,
        'fileUrl': fileUrl,
        'fileSize': file.size,
        'mimeType': file.extension,
      });

      // Create an actual interview session record
      final sessionDocId = await _firestoreService.createInterview(userId, {
        'resumeId': resumeDocId,
        'jobTitle': 'Senior Flutter Developer', // Mocked for now, could be dynamic
        'status': 'starting',
      });

      print('✓ Interview session created: $sessionDocId');
      Get.snackbar(
        'Session Initialized',
        'Your interview session is ready. Good luck!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );

      resumeId.value = resumeDocId;

      // Navigate to next step using the interview session ID
      Get.offNamed(AppRoutes.interviewQuestion, arguments: {'resumeId': sessionDocId});
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
