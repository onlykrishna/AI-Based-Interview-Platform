import 'package:ai_interview_platform/models/application_model.dart';
import 'package:ai_interview_platform/services/firebase/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/glass_container.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({Key? key}) : super(key: key);

  final RxInt _currentIndex = 0.obs;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.spaceBlue,
      body: Stack(
        children: [
          _buildBackgroundDecoration(),
          Obx(() => IndexedStack(
            index: _currentIndex.value,
            children: [
              _buildHomeTab(controller, authController),
              _buildJobsTab(controller),
              _buildProfileTab(authController, controller),
            ],
          )),
          Obx(() => _buildBottomNav()),
        ],
      ),
    );
  }

  Widget _buildHomeTab(HomeController controller, AuthController authController) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchRecentSessions();
          await controller.fetchJobs();
          await controller.fetchMyApplications();
        },
        color: AppColors.neonCyan,
        backgroundColor: AppColors.cardBg,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildAppBar(authController),
              const SizedBox(height: 32),
              _buildWelcomeCard(),
              const SizedBox(height: 40),
              
              _buildSectionHeader('Scheduled Interviews', () {
                // Could navigate to a dedicated interviews page
              }),
              const SizedBox(height: 16),
              _buildScheduledInterview(controller),
              
              _buildSectionHeader('Recent Practice', () {
                // Show all practice sessions
              }),
              const SizedBox(height: 16),
              Obx(() => controller.isLoading.value && controller.recentSessions.isEmpty
                ? const Center(child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: AppColors.neonCyan),
                  ))
                : _buildRecentSessions(controller)),
              
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJobsTab(HomeController controller) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Text(
              'OPEN ROLES',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _buildJobList(controller),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab(AuthController authController, HomeController homeController) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Text(
              'MY PROFILE',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            Obx(() {
              final user = authController.currentUser.value;
              return GlassContainer(
                padding: const EdgeInsets.all(24),
                borderRadius: 24,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.neonCyan.withOpacity(0.1),
                      child: const Icon(Icons.person, size: 50, color: AppColors.neonCyan),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      user?.fullName ?? 'Candidate',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      user?.email ?? '',
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14),
                    ),
                    const SizedBox(height: 32),
                    const SizedBox(height: 32),
                    _buildProfileButton(
                      'ADMIN PANEL',
                      Icons.admin_panel_settings_outlined,
                      () => Get.toNamed('/admin'),
                      isPrimary: user?.role == 'admin',
                      // Make it slightly visible even for non-admins for easier access during development/testing if needed
                      // or just leave it for admin role
                    ),
                    const SizedBox(height: 12),
                    _buildProfileButton('EDIT PROFILE', Icons.edit_outlined, () {}),
                    const SizedBox(height: 12),
                    _buildProfileButton('LOGOUT', Icons.logout_rounded, () => authController.signOut(), color: Colors.redAccent),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileButton(String label, IconData icon, VoidCallback onTap, {bool isPrimary = false, Color? color}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? AppColors.neonCyan : Colors.white.withOpacity(0.05),
          foregroundColor: isPrimary ? AppColors.spaceBlue : (color ?? Colors.white),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundDecoration() {
    return Stack(
      children: [
        Positioned(
          top: -100,
          right: -50,
          child: _buildGlow(AppColors.primaryBlue.withOpacity(0.1), 300),
        ),
        Positioned(
          bottom: 100,
          left: -100,
          child: _buildGlow(AppColors.neonCyan.withOpacity(0.05), 350),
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

  Widget _buildAppBar(AuthController authController) {
    return Obx(() {
      final user = authController.currentUser.value;
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'HELLO,',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Text(
                user?.fullName?.toUpperCase() ?? 'CANDIDATE',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          _buildProfileAvatar(user?.profilePicture),
        ],
      );
    });
  }

  Widget _buildProfileAvatar(String? url) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.neonCyan.withOpacity(0.3), width: 1.5),
      ),
      child: CircleAvatar(
        radius: 20,
        backgroundColor: Colors.white.withOpacity(0.1),
        backgroundImage: url != null ? NetworkImage(url) : null,
        child: url == null ? const Icon(Icons.person_outline, color: AppColors.neonCyan) : null,
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return GlassContainer(
      padding: const EdgeInsets.all(24),
      borderRadius: 24,
      blur: 15,
      opacity: 0.05,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.neonCyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.rocket_launch_outlined, color: AppColors.neonCyan),
          ),
          const SizedBox(height: 20),
          const Text(
            'Ready for your next big break?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Apply for open roles and sharpen your skills with AI-powered practice.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Get.toNamed(AppRoutes.interviewSetup),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.neonCyan,
              foregroundColor: AppColors.spaceBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('QUICK PRACTICE', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        TextButton(
          onPressed: onTap,
          child: Text(
            'VIEW ALL',
            style: TextStyle(
              color: AppColors.neonCyan.withOpacity(0.7),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScheduledInterview(HomeController controller) {
    return Obx(() {
      final scheduledApp = controller.myApplications.firstWhereOrNull(
        (app) => app.status == 'interview_scheduled' && app.interviewDate != null
      );

      if (scheduledApp == null) return const SizedBox.shrink();

      final dateStr = DateFormat('MMM dd, yyyy - hh:mm a').format(scheduledApp.interviewDate!);
      final job = controller.availableJobs.firstWhereOrNull((j) => j.id == scheduledApp.jobId);

      return Container(
        margin: const EdgeInsets.only(bottom: 24),
        child: GlassContainer(
          padding: const EdgeInsets.all(20),
          borderRadius: 24,
          gradient: LinearGradient(
            colors: [AppColors.neonCyan.withOpacity(0.2), Colors.transparent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.neonCyan,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(color: AppColors.neonCyan.withOpacity(0.5), blurRadius: 10, spreadRadius: 1),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'UPCOMING INTERVIEW',
                      style: TextStyle(color: AppColors.neonCyan, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      job?.title ?? 'AI Interview',
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateStr,
                      style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Get.toNamed('/interview-setup', arguments: {'applicationId': scheduledApp.id, 'jobTitle': job?.title});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonCyan,
                  foregroundColor: AppColors.spaceBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                child: const Text('JOIN', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildJobList(HomeController controller) {
    return Obx(() {
      if (controller.availableJobs.isEmpty) {
        return _buildEmptyState('No open positions at the moment');
      }

      return Column(
        children: controller.availableJobs.map((job) {
          final isApplied = controller.myApplications.any((app) => app.jobId == job.id);
          
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: GlassContainer(
              padding: const EdgeInsets.all(20),
              borderRadius: 20,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${job.location} • ${job.type}',
                          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: job.requirements.take(2).map((req) {
                              return Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  req,
                                  style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        job.salary,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: isApplied ? null : () => _showApplyConfirm(job),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isApplied ? Colors.grey.withOpacity(0.2) : AppColors.neonCyan.withOpacity(0.1),
                          foregroundColor: isApplied ? Colors.white24 : AppColors.neonCyan,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          minimumSize: const Size(80, 36),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: isApplied ? Colors.transparent : AppColors.neonCyan.withOpacity(0.3)),
                          ),
                        ),
                        child: Text(isApplied ? 'APPLIED' : 'APPLY', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }


  Widget _buildRecentSessions(HomeController controller) {
    return Obx(() {
      if (controller.recentSessions.isEmpty) {
        return _buildEmptyState('No recent sessions found');
      }

      return Column(
        children: controller.recentSessions.take(3).map((session) {
          final status = session['status'] ?? 'unknown';
          final isCompleted = status == 'completed';
          
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () {
                if (isCompleted) {
                  Get.toNamed('/report', arguments: {'interviewId': session['id']});
                }
              },
              child: GlassContainer(
                padding: const EdgeInsets.all(16),
                borderRadius: 16,
                child: Row(
                  children: [
                    Icon(
                      isCompleted ? Icons.check_circle_outline : Icons.timelapse_rounded,
                      color: isCompleted ? AppColors.success : AppColors.neonCyan,
                      size: 20,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (session['jobTitle'] ?? 'AI Interview').toString().toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            isCompleted ? 'View Performance Report' : 'In Progress',
                            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, color: Colors.white10, size: 12),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.03)),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, color: Colors.white.withOpacity(0.1), size: 32),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _showApplyConfirm(var job) {
    Get.dialog(
      GlassContainer(
        margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 250),
        padding: const EdgeInsets.all(24),
        borderRadius: 24,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline, color: AppColors.neonCyan, size: 48),
            const SizedBox(height: 24),
            Text(
              'Apply for ${job.title}?',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Your profile and resume will be shared with the recruitment team.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: TextButton(onPressed: Get.back, child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      _applyForJob(job);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.neonCyan, foregroundColor: AppColors.spaceBlue),
                    child: const Text('CONFIRM'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _applyForJob(var job) async {
    final controller = Get.find<HomeController>();
    final authController = Get.find<AuthController>();
    final firestore = Get.find<FirestoreService>();
    
    try {
      final app = ApplicationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: authController.currentUser.value!.id,
        jobId: job.id,
        status: 'pending',
        appliedAt: DateTime.now(),
      );
      
      await firestore.createApplication(app);
      controller.fetchMyApplications();
      Get.snackbar('Success', 'Application submitted!', snackPosition: SnackPosition.BOTTOM, backgroundColor: AppColors.success, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to apply: $e');
    }
  }

  Widget _buildBottomNav() {
    return Positioned(
      bottom: 24,
      left: 24,
      right: 24,
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: 24,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.home_rounded, 'Home', 0),
            _buildNavItem(Icons.work_outline_rounded, 'Jobs', 1),
            _buildNavItem(Icons.person_outline_rounded, 'Profile', 2),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _currentIndex.value == index;
    return GestureDetector(
      onTap: () => _currentIndex.value = index,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? AppColors.neonCyan : Colors.white54,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? AppColors.neonCyan : Colors.white54,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

