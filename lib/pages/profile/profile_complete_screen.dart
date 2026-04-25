import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/profile_controller.dart';
import '../../widgets/glass_container.dart';
import '../../theme/app_colors.dart';

class ProfileCompleteScreen extends StatelessWidget {
  const ProfileCompleteScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());

    return Scaffold(
      backgroundColor: AppColors.spaceBlue,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildHeader(),
                  const SizedBox(height: 32),
                  
                  GlassContainer(
                    padding: const EdgeInsets.all(24),
                    borderRadius: 24,
                    blur: 15,
                    opacity: 0.05,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('Basic Information'),
                        const SizedBox(height: 16),
                        _buildInputField(
                          controller: controller.phoneController,
                          label: 'Phone Number',
                          hint: '+1 234 567 890',
                          icon: Icons.phone_android_rounded,
                        ),
                        const SizedBox(height: 20),
                        _buildInputField(
                          controller: controller.experienceController,
                          label: 'Years of Experience',
                          hint: 'e.g. 5 Years',
                          icon: Icons.work_outline_rounded,
                        ),
                        const SizedBox(height: 20),
                        _buildInputField(
                          controller: controller.bioController,
                          label: 'Brief Bio',
                          hint: 'Tell us about yourself...',
                          icon: Icons.description_outlined,
                          maxLines: 3,
                        ),
                        
                        const SizedBox(height: 32),
                        _buildSectionTitle('Skills & Expertise'),
                        const SizedBox(height: 16),
                        _buildSkillInput(controller),
                        const SizedBox(height: 12),
                        _buildSkillsChips(controller),
                        
                        const SizedBox(height: 32),
                        _buildSectionTitle('Resume'),
                        const SizedBox(height: 16),
                        _buildResumePicker(controller),
                        
                        const SizedBox(height: 40),
                        _buildSubmitButton(controller),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        Positioned(
          top: -50,
          left: -50,
          child: _buildGlow(AppColors.neonCyan.withOpacity(0.1), 250),
        ),
        Positioned(
          bottom: 100,
          right: -80,
          child: _buildGlow(Colors.purple.withOpacity(0.1), 350),
        ),
      ],
    );
  }

  Widget _buildGlow(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: size / 2,
            spreadRadius: size / 4,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Complete Your Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Let AI know you better for accurate interview questions',
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AppColors.neonCyan,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
            prefixIcon: Icon(icon, color: AppColors.neonCyan.withOpacity(0.7), size: 20),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.neonCyan, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkillInput(ProfileController controller) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller.skillInputController,
            onSubmitted: (_) => controller.addSkill(),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Add a skill (e.g. Flutter)',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          onPressed: controller.addSkill,
          icon: const Icon(Icons.add_circle_outline, color: AppColors.neonCyan, size: 32),
        ),
      ],
    );
  }

  Widget _buildSkillsChips(ProfileController controller) {
    return Obx(() {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: controller.skills.map((skill) {
          return Chip(
            label: Text(skill, style: const TextStyle(color: Colors.white, fontSize: 12)),
            backgroundColor: AppColors.neonCyan.withOpacity(0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: AppColors.neonCyan.withOpacity(0.3)),
            ),
            deleteIcon: const Icon(Icons.close, size: 14, color: Colors.white70),
            onDeleted: () => controller.removeSkill(skill),
          );
        }).toList(),
      );
    });
  }

  Widget _buildResumePicker(ProfileController controller) {
    return Obx(() {
      final hasResume = controller.resumeName.value.isNotEmpty;
      return InkWell(
        onTap: controller.pickResume,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasResume ? AppColors.neonCyan : Colors.white.withOpacity(0.1),
              style: BorderStyle.solid,
            ),
          ),
          child: Column(
            children: [
              Icon(
                hasResume ? Icons.check_circle_outline_rounded : Icons.cloud_upload_outlined,
                color: hasResume ? AppColors.neonCyan : Colors.white.withOpacity(0.4),
                size: 32,
              ),
              const SizedBox(height: 12),
              Text(
                hasResume ? controller.resumeName.value : 'Upload Resume (PDF/DOC)',
                style: TextStyle(
                  color: hasResume ? Colors.white : Colors.white.withOpacity(0.4),
                  fontWeight: hasResume ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSubmitButton(ProfileController controller) {
    return Obx(() {
      return SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.completeProfile,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.neonCyan,
            foregroundColor: AppColors.spaceBlue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: controller.isLoading.value
              ? const CircularProgressIndicator(color: AppColors.spaceBlue)
              : const Text(
                  'FINISH SETUP',
                  style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
                ),
        ),
      );
    });
  }
}
