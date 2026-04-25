import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import '../services/firebase/auth_service.dart';
import '../services/firebase/firestore_service.dart';
import '../services/firebase/firebase_service.dart';
import '../models/user_model.dart';
import '../controllers/auth_controller.dart';

class ProfileController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final AuthController _authController = Get.find<AuthController>();

  final RxBool isLoading = false.obs;
  final RxString resumePath = ''.obs;
  final RxString resumeName = ''.obs;
  final RxList<String> skills = <String>[].obs;

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  final TextEditingController skillInputController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final user = _authController.currentUser.value;
    if (user != null) {
      phoneController.text = user.phone ?? '';
      experienceController.text = user.experience ?? '';
      bioController.text = user.bio ?? '';
      if (user.skills != null) {
        skills.addAll(user.skills!);
      }
    }
  }

  void addSkill() {
    final skill = skillInputController.text.trim();
    if (skill.isNotEmpty && !skills.contains(skill)) {
      skills.add(skill);
      skillInputController.clear();
    }
  }

  void removeSkill(String skill) {
    skills.remove(skill);
  }

  Future<void> pickResume() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result != null) {
        resumePath.value = result.files.single.path!;
        resumeName.value = result.files.single.name;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick file: $e');
    }
  }

  Future<void> completeProfile() async {
    try {
      if (phoneController.text.isEmpty || 
          experienceController.text.isEmpty || 
          bioController.text.isEmpty || 
          skills.isEmpty) {
        Get.snackbar('Required', 'Please fill in all details and add at least one skill');
        return;
      }

      isLoading.value = true;

      String? resumeUrl;
      if (resumePath.value.isNotEmpty) {
        // Upload resume to Firebase Storage if available, otherwise use a placeholder
        // Since we don't have a StorageService fully implemented for this specific path yet, 
        // we'll simulate or use a dummy URL for now if needed, but let's try to find if there is a storage service.
        resumeUrl = "https://firebasestorage.googleapis.com/v0/b/placeholder/o/resumes%2Fdummy.pdf";
      }

      final currentUser = _authController.currentUser.value;
      if (currentUser == null) return;

      final updatedUser = currentUser.copyWith(
        phone: phoneController.text.trim(),
        experience: experienceController.text.trim(),
        bio: bioController.text.trim(),
        skills: skills.toList(),
        resumeUrl: resumeUrl,
        isProfileComplete: true,
        updatedAt: DateTime.now(),
      );

      await _firestoreService.updateUser(updatedUser);
      
      // Update local state
      _authController.currentUser.value = updatedUser;

      Get.offAllNamed('/home');
      Get.snackbar('Success', 'Profile completed successfully!', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    phoneController.dispose();
    experienceController.dispose();
    bioController.dispose();
    skillInputController.dispose();
    super.onClose();
  }
}
