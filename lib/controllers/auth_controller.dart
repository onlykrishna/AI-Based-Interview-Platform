import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../services/firebase/auth_service.dart';
import '../models/user_model.dart';
import '../services/firebase/firebase_service.dart';
import '../theme/app_colors.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  // Observables
  final RxBool isLoading = false.obs;
  final RxBool isAuthenticated = false.obs;
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxString errorMessage = ''.obs;
  final RxBool showPassword = false.obs;

  // Form controllers
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late TextEditingController fullNameController;

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    fullNameController = TextEditingController();

    // Listen to auth state changes
    _authService.authStateChanges.listen((user) async {
      if (user != null) {
        isAuthenticated.value = true;
        // Load user profile
        final userProfile = await _authService.getCurrentUserProfile();
        currentUser.value = userProfile;
      } else {
        isAuthenticated.value = false;
        currentUser.value = null;
      }
    });

    // Check initial auth state
    _checkAuthState();
  }

  // Check current auth state
  Future<void> _checkAuthState() async {
    try {
      if (_authService.isAuthenticated) {
        final userProfile = await _authService.getCurrentUserProfile();
        if (userProfile != null) {
          currentUser.value = userProfile;
          isAuthenticated.value = true;
        }
      }
    } catch (e) {
      print('Error checking auth state: $e');
    }
  }

  // Sign up
  Future<void> signUp() async {
    try {
      // Validate
      if (emailController.text.isEmpty || passwordController.text.isEmpty) {
        errorMessage.value = 'Please fill in all fields';
        return;
      }

      isLoading.value = true;
      errorMessage.value = '';

      final user = await _authService.signUpWithEmail(
        email: emailController.text.trim(),
        password: passwordController.text,
        fullName: fullNameController.text.trim(),
      );

      currentUser.value = user;
      isAuthenticated.value = true;

      // Clear form
      emailController.clear();
      passwordController.clear();
      fullNameController.clear();

      // Navigate based on profile status
      if (user.role == 'admin') {
        Get.offAllNamed('/admin');
      } else if (!user.isProfileComplete) {
        Get.offAllNamed('/profile-complete');
      } else {
        Get.offAllNamed('/home');
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // Sign in
  Future<void> signIn() async {
    try {
      // Validate
      if (emailController.text.isEmpty || passwordController.text.isEmpty) {
        errorMessage.value = 'Please fill in all fields';
        return;
      }

      isLoading.value = true;
      errorMessage.value = '';

      final user = await _authService.signInWithEmail(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      currentUser.value = user;
      isAuthenticated.value = true;

      // Clear form
      emailController.clear();
      passwordController.clear();

      // Navigate based on profile status
      if (user.role == 'admin') {
        Get.offAllNamed('/admin');
      } else if (!user.isProfileComplete) {
        Get.offAllNamed('/profile-complete');
      } else {
        Get.offAllNamed('/home');
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      isLoading.value = true;
      await _authService.signOut();
      currentUser.value = null;
      isAuthenticated.value = false;
      Get.offNamed('/login');
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Forgot password
  Future<void> forgotPassword(String email) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await _authService.sendPasswordResetEmail(email);
      Get.snackbar(
        'Success',
        'Password reset link sent to $email',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    showPassword.value = !showPassword.value;
  }

  @override
  void onClose() {
    super.onClose();
  }
}
