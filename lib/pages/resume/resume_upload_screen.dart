import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dotted_border/dotted_border.dart';
import '../../controllers/resume_controller.dart';
import '../../widgets/custom/custom_button.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimensions.dart';

class ResumeUploadScreen extends StatelessWidget {
  const ResumeUploadScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final resumeController = Get.put(ResumeController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Upload Resume',
          style: TextStyle(color: AppColors.dark, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.dark),
          onPressed: Get.back,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Indicator
            _buildProgressIndicator(),
            const SizedBox(height: AppDimensions.spacingXLarge),

            // Header
            const Text(
              'Step 1 of 3: Resume',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingSmall),
            Text(
              'Upload your resume (PDF format)',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: AppDimensions.spacingXLarge),

            // Upload Area
            Obx(() {
              if (resumeController.selectedResume.value == null) {
                return _buildUploadArea(resumeController);
              } else {
                return _buildFilePreview(resumeController);
              }
            }),
            const SizedBox(height: AppDimensions.spacingXLarge),

            // Error Message
            Obx(() {
              if (resumeController.errorMessage.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  resumeController.errorMessage.value,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                ),
              );
            }),
            const SizedBox(height: AppDimensions.spacingXLarge),

            // Next Button
            Obx(() {
              return CustomButton(
                label: 'Next',
                isLoading: resumeController.isLoading.value,
                onPressed: resumeController.selectedResume.value != null
                    ? () => resumeController.uploadAndProceed()
                    : null,
                width: double.infinity,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (int i = 1; i <= 3; i++)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: i <= 1 ? AppColors.primary : Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      i == 1
                          ? 'Resume'
                          : i == 2
                          ? 'Details'
                          : 'Setup',
                      style: TextStyle(
                        fontSize: 12,
                        color: i <= 1 ? AppColors.primary : Colors.grey,
                        fontWeight: i <= 1
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildUploadArea(ResumeController controller) {
    return GestureDetector(
      onTap: controller.pickResume,
      child: DottedBorder(
        color: AppColors.primary,
        borderType: BorderType.RRect,
        radius: const Radius.circular(12),
        dashPattern: const [8, 4],
        strokeWidth: 2,
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.paddingXLarge),
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_upload_outlined,
                size: 48,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppDimensions.spacingMedium),
              const Text(
                'Select File',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingSmall),
              Text(
                'Click to browse or drag & drop PDF',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: AppDimensions.spacingMedium),
              Text(
                'File size: Max 5MB | Format: PDF only',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilePreview(ResumeController controller) {
    final resume = controller.selectedResume.value;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.description_outlined,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppDimensions.paddingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resume?.name ?? 'resume.pdf',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.dark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${(resume?.size ?? 0) ~/ 1024} KB',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: controller.clearResume,
            icon: const Icon(Icons.close, color: Colors.red),
          ),
        ],
      ),
    );
  }
}
