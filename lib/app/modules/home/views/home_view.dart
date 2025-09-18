import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../tasks/controllers/task_controller.dart';
import '../../pomodoro/controllers/pomodoro_controller.dart';
import '../../../global_widgets/task_card.dart';
import '../../../global_widgets/pomodoro_card.dart';
import '../../../global_widgets/stats_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final taskController = Get.find<TaskController>();
    final pomodoroController = Get.find<PomodoroController>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Custom App Bar
              SliverToBoxAdapter(
                child: _buildHeader(taskController).animate().slideY(
                  begin: -0.3,
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                ),
              ),

              // Quick Actions
              SliverToBoxAdapter(
                child: _buildQuickActions(context).animate().slideX(
                  begin: -0.3,
                  delay: const Duration(milliseconds: 200),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                ),
              ),

              // Pomodoro Timer Card
              SliverToBoxAdapter(
                child: PomodoroCard(controller: pomodoroController).animate().scale(
                  begin: const Offset(0.8, 0.8),
                  delay: const Duration(milliseconds: 400),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                ),
              ),

              // Progress Overview
              SliverToBoxAdapter(
                child: _buildProgressSection(taskController).animate().slideY(
                  begin: 0.3,
                  delay: const Duration(milliseconds: 600),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                ),
              ),

              // Today's Tasks
              SliverToBoxAdapter(
                child: _buildTodaysTasks(taskController).animate().fadeIn(
                  delay: const Duration(milliseconds: 800),
                  duration: const Duration(milliseconds: 600),
                ),
              ),

              // Bottom padding
              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader(TaskController taskController) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ready to focus?',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.aboutUs),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.groups,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Obx(() => _buildMotivationalMessage(taskController)),
        ],
      ),
    );
  }

  Widget _buildMotivationalMessage(TaskController taskController) {
    final progress = taskController.userProgress;
    String message = progress?.getMotivationalMessage() ?? "Let's get started! 🚀";
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _buildQuickActionButton(
              icon: Icons.add_task,
              label: 'Add Task',
              color: AppColors.primary,
              onTap: () => _showCreateTaskDialog(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildQuickActionButton(
              icon: Icons.timer,
              label: 'Quick Focus',
              color: AppColors.secondary,
              onTap: () => _startQuickPomodoro(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildQuickActionButton(
              icon: Icons.analytics,
              label: 'Progress',
              color: AppColors.accent,
              onTap: () => _showProgressScreen(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection(TaskController taskController) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Obx(() {
        final stats = taskController.getTaskStatistics();
        final progress = taskController.userProgress;
        
        return Row(
          children: [
            Expanded(
              child: StatsCard(
                title: 'Tasks',
                value: '${stats['completed']}/${stats['total']}',
                subtitle: 'Completed',
                color: AppColors.primary,
                progress: taskController.completionRate,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatsCard(
                title: 'Streak',
                value: '${progress?.currentStreak ?? 0}',
                subtitle: 'Days',
                color: AppColors.streak,
                progress: (progress?.currentStreak ?? 0) / 30,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatsCard(
                title: 'Level',
                value: '${progress?.level ?? 1}',
                subtitle: '${progress?.experiencePoints ?? 0} XP',
                color: AppColors.gold,
                progress: progress?.levelProgress ?? 0.0,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTodaysTasks(TaskController taskController) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Tasks",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              TextButton(
                onPressed: () => _showAllTasks(),
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() {
            final todaysTasks = taskController.todaysTasks;
            
            if (todaysTasks.isEmpty) {
              return _buildEmptyState();
            }
            
            return Column(
              children: todaysTasks
                  .take(3) // Show only first 3 tasks
                  .map((task) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TaskCard(
                          task: task,
                          onTap: () => taskController.showTaskDetails(task),
                          onToggle: () => taskController.toggleTaskCompletion(task.id),
                          onStartPomodoro: () => _startPomodoroForTask(task),
                        ),
                      ))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.task_alt,
              size: 48,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No tasks for today',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add your first task to get started!',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _showCreateTaskDialog,
            child: const Text('Add Task'),
          ),
        ],
      ),
    );
  }


  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.timer),
            label: 'Focus',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Progress',
          ),
        ],
        onTap: (index) => _onNavItemTapped(index),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _onNavItemTapped(int index) {
    switch (index) {
      case 0:
        // Already on home
        break;
      case 1:
        _showAllTasks();
        break;
      case 2:
        _showPomodoroScreen();
        break;
      case 3:
        _showProgressScreen();
        break;
    }
  }

  void _showCreateTaskDialog() {
    Get.toNamed('/add-task');
  }

  void _showAllTasks() {
    Get.toNamed('/tasks');
  }

  void _showPomodoroScreen() {
    Get.toNamed('/pomodoro');
  }

  void _showProgressScreen() {
    final taskController = Get.find<TaskController>();
    taskController.showProgressView();
  }

  void _startQuickPomodoro() {
    final pomodoroController = Get.find<PomodoroController>();
    pomodoroController.addQuickFocusSession(25);
    pomodoroController.startTimer();
    _showPomodoroScreen();
  }

  void _startPomodoroForTask(task) {
    final pomodoroController = Get.find<PomodoroController>();
    
    // Set the current task which will configure the timer duration
    pomodoroController.setCurrentTask(task);
    
    // Start the timer immediately
    pomodoroController.startTimer();
    
    // Navigate directly to the Focus Session screen
    Get.toNamed('/pomodoro');
    
    // Show brief success message
    Get.snackbar(
      'Focus Session Started! 🎯',
      'Timer started for "${task.title}" (${task.pomodoroDuration} minutes)',
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.TOP,
      icon: const Icon(Icons.timer, color: Colors.white),
    );
  }
}