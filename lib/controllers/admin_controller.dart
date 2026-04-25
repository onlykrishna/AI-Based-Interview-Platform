import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/job_model.dart';
import '../models/application_model.dart';
import '../models/user_model.dart';
import '../services/firebase/firestore_service.dart';
import '../theme/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminController extends GetxController {
  final FirestoreService _firestore = Get.find<FirestoreService>();
  
  var jobs = <JobModel>[].obs;
  var applications = <ApplicationModel>[].obs;
  var isLoading = false.obs;
  var users = <String, UserModel>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAdminData();
  }

  Future<void> fetchAdminData() async {
    isLoading.value = true;
    try {
      // In a real app, you'd have a specific admin query
      // For now, let's fetch all applications
      final snapshot = await FirebaseFirestore.instance.collection('applications').get();
      applications.value = snapshot.docs.map((doc) => ApplicationModel.fromMap(doc.id, doc.data())).toList();
      
      final jobSnapshot = await FirebaseFirestore.instance.collection('jobs').get();
      jobs.value = jobSnapshot.docs.map((doc) => JobModel.fromMap(doc.id, doc.data())).toList();
      
      // Fetch user details for each application
      for (var app in applications) {
        if (!users.containsKey(app.userId)) {
          final userDoc = await FirebaseFirestore.instance.collection('users').doc(app.userId).get();
          if (userDoc.exists) {
            users[app.userId] = UserModel.fromMap(userDoc.id, userDoc.data()!);
          }
        }
      }
    } catch (e) {
      print('Error fetching admin data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> scheduleInterview(String applicationId, DateTime date) async {
    try {
      await FirebaseFirestore.instance.collection('applications').doc(applicationId).update({
        'status': 'interview_scheduled',
        'interviewDate': Timestamp.fromDate(date),
      });
      
      // Update local state
      final index = applications.indexWhere((app) => app.id == applicationId);
      if (index != -1) {
        final updated = applications[index];
        final user = users[updated.userId];
        
        applications[index] = ApplicationModel(
          id: updated.id,
          userId: updated.userId,
          jobId: updated.jobId,
          status: 'interview_scheduled',
          appliedAt: updated.appliedAt,
          interviewDate: date,
        );

        // Simulation: Send email notification
        print('--------------------------------------------------');
        print('📧 MOCK EMAIL NOTIFICATION SENT');
        print('To: ${user?.email ?? "Unknown"}');
        print('Subject: Your Interview is Scheduled!');
        print('Body: Hello ${user?.fullName}, your interview has been scheduled for ${date.toString()}. Please join the app at this time.');
        print('--------------------------------------------------');
      }
      
      Get.snackbar(
        'Success', 
        'Interview scheduled and email notification sent!',
        backgroundColor: AppColors.neonCyan.withOpacity(0.2),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to schedule: $e');
    }
  }

  Future<void> deleteJob(String jobId) async {
    try {
      await FirebaseFirestore.instance.collection('jobs').doc(jobId).delete();
      jobs.removeWhere((j) => j.id == jobId);
      Get.snackbar('Success', 'Job removed successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete job: $e');
    }
  }
  
  Future<void> createJob(JobModel job) async {
    try {
      await FirebaseFirestore.instance.collection('jobs').doc(job.id).set(job.toMap());
      jobs.add(job);
      Get.snackbar('Success', 'Job posted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to post job: $e');
    }
  }
}
