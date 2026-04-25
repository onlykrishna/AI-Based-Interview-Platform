import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/firebase/firestore_service.dart';
import 'auth_controller.dart';
import '../models/job_model.dart';
import '../models/application_model.dart';

class HomeController extends GetxController {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();
  final AuthController _authController = Get.find<AuthController>();

  // Observables
  final RxBool isLoading = false.obs;
  final RxList<Map<String, dynamic>> recentSessions = <Map<String, dynamic>>[].obs;
  final RxList<JobModel> availableJobs = <JobModel>[].obs;
  final RxList<ApplicationModel> myApplications = <ApplicationModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _checkProfileCompletion();
    
    // Initial fetch
    fetchJobs();
    
    // Listen to user changes to reset streams
    ever(_authController.currentUser, (user) {
      if (user != null) {
        _bindStreams(user.id);
        fetchJobs();
        fetchMyApplications();
      } else {
        recentSessions.clear();
        myApplications.clear();
      }
    });

    if (_authController.currentUser.value != null) {
      _bindStreams(_authController.currentUser.value!.id);
      fetchMyApplications();
    }
  }

  void _bindStreams(String userId) {
    recentSessions.bindStream(_firestoreService.getUserInterviewsStream(userId));
  }

  void _checkProfileCompletion() {
    final user = _authController.currentUser.value;
    if (user != null && !user.isProfileComplete && user.role != 'admin') {
      Future.delayed(Duration.zero, () {
        Get.offNamed('/profile-complete');
      });
    }
  }

  Future<void> fetchRecentSessions() async {
    // Manual refresh if needed, though stream handles it
    try {
      final userId = _authController.currentUser.value?.id;
      if (userId == null) return;

      isLoading.value = true;
      final sessions = await _firestoreService.getUserInterviews(userId);
      recentSessions.assignAll(sessions);
    } catch (e) {
      print('HomeController: Error fetching sessions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchJobs() async {
    try {
      final jobs = await _firestoreService.getAllJobs();
      availableJobs.assignAll(jobs);
    } catch (e) {
      print('HomeController: Error fetching jobs: $e');
    }
  }

  Future<void> fetchMyApplications() async {
    try {
      final userId = _authController.currentUser.value?.id;
      if (userId == null) return;

      final applications = await _firestoreService.getUserApplications(userId);
      myApplications.assignAll(applications);
    } catch (e) {
      print('HomeController: Error fetching applications: $e');
    }
  }
}

