import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dotted_border/dotted_border.dart';
import '../../controllers/resume_controller.dart';
import '../../theme/app_colors.dart';
import '../../widgets/glass_container.dart';

class ResumeUploadScreen extends StatelessWidget {
  const ResumeUploadScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final resumeController = Get.put(ResumeController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryBlue.withOpacity(0.15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withOpacity(0.1),
                    blurRadius: 100,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    'Upload Your\nResume',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Our AI will analyze your experience to tailor the interview questions.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Progress Indicator
                  _buildProgressIndicator(),
                  const SizedBox(height: 40),

                  // Upload Area
                  Obx(() {
                    if (resumeController.selectedResume.value == null) {
                      return _buildUploadArea(resumeController);
                    } else {
                      return _buildFilePreview(resumeController);
                    }
                  }),
                  const SizedBox(height: 24),

                  // Error Message
                  Obx(() {
                    if (resumeController.errorMessage.value.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              resumeController.errorMessage.value,
                              style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 40),

                  // Next Button
                  Obx(() {
                    return Container(
                      width: double.infinity,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: resumeController.selectedResume.value != null
                              ? [AppColors.primaryBlue, AppColors.neonCyan]
                              : [AppColors.surface, AppColors.surface],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: resumeController.selectedResume.value != null ? [
                          BoxShadow(
                            color: AppColors.primaryBlue.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ] : [],
                      ),
                      child: ElevatedButton(
                        onPressed: resumeController.selectedResume.value != null && !resumeController.isLoading.value
                            ? () => resumeController.uploadAndProceed()
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: resumeController.isLoading.value
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                'Next Step',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    );
                  }),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      children: [
        _buildStepIndicator('Resume', true),
        _buildStepDivider(false),
        _buildStepIndicator('Setup', false),
        _buildStepDivider(false),
        _buildStepIndicator('Final', false),
      ],
    );
  }

  Widget _buildStepIndicator(String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.neonCyan : Colors.white24,
            boxShadow: isActive ? [
              BoxShadow(color: AppColors.neonCyan.withOpacity(0.5), blurRadius: 10)
            ] : [],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white24,
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStepDivider(bool isCompleted) {
    return Expanded(
      child: Container(
        height: 1,
        margin: const EdgeInsets.only(bottom: 18),
        color: isCompleted ? AppColors.neonCyan : Colors.white12,
      ),
    );
  }

  Widget _buildUploadArea(ResumeController controller) {
    return GestureDetector(
      onTap: controller.pickResume,
      child: DottedBorder(
        color: AppColors.primaryBlue.withOpacity(0.5),
        borderType: BorderType.RRect,
        radius: const Radius.circular(24),
        dashPattern: const [8, 4],
        strokeWidth: 2,
        child: GlassContainer(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 60),
          color: AppColors.cardBg,
          opacity: 0.4,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_upload_outlined,
                  size: 40,
                  color: AppColors.neonCyan,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Upload PDF Resume',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Max size: 5MB',
                style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.4)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilePreview(ResumeController controller) {
    final resume = controller.selectedResume.value;

    return GlassContainer(
      padding: const EdgeInsets.all(20),
      color: AppColors.cardBg,
      opacity: 0.6,
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.picture_as_pdf,
              color: Colors.redAccent,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resume?.name ?? 'resume.pdf',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${(resume?.size ?? 0) ~/ 1024} KB',
                  style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4)),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: controller.clearResume,
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }
}
